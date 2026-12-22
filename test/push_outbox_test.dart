import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:codeal/core/services/push_outbox.dart';

// Checks the offline retry queue used for FCM push requests.

const seller = PushTarget(
  actorId: 'buyerB',
  recipientId: 'seller1',
  notificationId: 'g1_memberJoined_buyerB_1',
);
const member = PushTarget(
  actorId: 'buyerB',
  recipientId: 'buyerA',
  notificationId: 'g1_memberJoined_buyerB_1',
);

/// Phone storage that is broken (disk full, corrupted preferences).
class _BrokenPreferences implements SharedPreferences {
  @override
  String? getString(String key) => null;

  @override
  Future<bool> setString(String key, String value) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const admins = PushTarget(
  actorId: 'buyerB',
  notificationId: 'verificationSubmitted_buyerB_1',
  admin: true,
);

void main() {
  late List<http.Request> requests;
  late http.Response Function(http.Request request) answer;
  late DateTime now;
  String? uid;

  PushOutbox outbox({
    String url = 'https://push.example.com/',
    Future<String?> Function()? idToken,
    Future<SharedPreferences> Function()? preferences,
  }) => PushOutbox(
    backendUrl: url,
    client: MockClient((request) async {
      requests.add(request);
      return answer(request);
    }),
    idToken: idToken ?? () async => 'id-token',
    currentUid: () => uid,
    clock: () => now,
    preferences: preferences,
  );

  http.Response notFound(int count) => http.Response(
    jsonEncode({
      'results': [
        for (var i = 0; i < count; i++)
          {'status': 'retry', 'reason': 'not_found'},
      ],
    }),
    200,
  );

  http.Response results(List<String> statuses) => http.Response(
    jsonEncode({
      'results': [
        for (final status in statuses) {'status': status},
      ],
    }),
    200,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    requests = [];
    answer = (_) => results(['sent', 'sent', 'sent']);
    now = DateTime(2026, 12, 20, 12);
    uid = 'buyerB';
  });

  test('without a backend URL nothing is stored or sent', () async {
    final disabled = outbox(url: '');
    expect(disabled.isEnabled, isFalse);
    await disabled.enqueue([seller]);
    await disabled.flush();
    expect(await disabled.pendingCount(), 0);
    expect(requests, isEmpty);
  });

  test(
    'sends the queued records with the ID token and empties the queue',
    () async {
      final box = outbox();
      await box.enqueue([seller, member, admins]);
      await box.flush();

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.url.toString(), 'https://push.example.com/push');
      expect(request.headers['authorization'], 'Bearer id-token');
      expect(jsonDecode(request.body), {
        'items': [
          {
            'recipientId': 'seller1',
            'notificationId': 'g1_memberJoined_buyerB_1',
          },
          {
            'recipientId': 'buyerA',
            'notificationId': 'g1_memberJoined_buyerB_1',
          },
          {'admin': true, 'notificationId': 'verificationSubmitted_buyerB_1'},
        ],
      });
      expect(await box.pendingCount(), 0);
    },
  );

  test('keeps everything when the phone is offline, sends it later', () async {
    final box = outbox();
    answer = (_) => throw http.ClientException('No internet');
    await box.enqueue([seller, member]);
    await box.flush();
    expect(await box.pendingCount(), 2);

    answer = (_) => results(['sent', 'sent']);
    await box.flush();
    expect(await box.pendingCount(), 0);
    expect(requests, hasLength(2));
    box.dispose();
  });

  test('the queue survives an app restart', () async {
    answer = (_) => http.Response('down', 503);
    final first = outbox();
    await first.enqueue([seller]);
    await first.flush();
    first.dispose();

    answer = (_) => results(['sent']);
    final afterRestart = outbox();
    expect(await afterRestart.pendingCount(), 1);
    await afterRestart.flush();
    expect(await afterRestart.pendingCount(), 0);
  });

  test(
    'only "retry" answers stay queued; sent, duplicate and rejected are done',
    () async {
      final box = outbox();
      answer = (_) => results(['retry', 'duplicate', 'rejected']);
      await box.enqueue([seller, member, admins]);
      await box.flush();
      expect(await box.pendingCount(), 1);

      answer = (_) => results(['sent']);
      await box.flush();
      expect(jsonDecode(requests.last.body)['items'], [
        {
          'recipientId': 'seller1',
          'notificationId': 'g1_memberJoined_buyerB_1',
        },
      ]);
      expect(await box.pendingCount(), 0);
      box.dispose();
    },
  );

  test('the same record is queued once', () async {
    final box = outbox();
    await box.enqueue([seller]);
    await box.enqueue([seller]);
    expect(await box.pendingCount(), 1);
  });

  test('a refused Firestore write removes its push request', () async {
    final box = outbox();
    await box.enqueue([seller, member]);
    await box.discard(member);
    await box.flush();
    expect(jsonDecode(requests.single.body)['items'], hasLength(1));
  });

  test('requests older than 23 hours are dropped without sending', () async {
    final box = outbox();
    await box.enqueue([seller]);
    now = now.add(const Duration(hours: 24));
    await box.flush();
    expect(requests, isEmpty);
    expect(await box.pendingCount(), 0);
  });

  test("only the signed-in user's requests are sent", () async {
    final box = outbox();
    await box.enqueue([seller]);
    uid = 'someoneElse';
    await box.flush();
    expect(requests, isEmpty);
    expect(await box.pendingCount(), 1);

    uid = null;
    await box.flush();
    expect(requests, isEmpty);

    uid = 'buyerB';
    await box.flush();
    expect(requests, hasLength(1));
  });

  test('a 401 (expired sign-in) keeps the request, a 400 drops it', () async {
    final box = outbox();
    answer = (_) => http.Response('{"error":"invalid_token"}', 401);
    await box.enqueue([seller]);
    await box.flush();
    expect(await box.pendingCount(), 1);

    answer = (_) => http.Response('{"error":"no_items"}', 400);
    await box.flush();
    expect(await box.pendingCount(), 0);
    box.dispose();
  });

  test('a record that never appears is dropped after 3 "not_found" answers '
      'and 30 minutes, not retried for 23 hours', () async {
    final box = outbox();
    answer = (_) => notFound(1);
    await box.enqueue([seller]);

    // Three answers within a few minutes: still kept (the sender's write
    // may simply not have synced yet).
    for (var i = 0; i < 3; i++) {
      now = now.add(const Duration(minutes: 1));
      await box.flush();
    }
    expect(await box.pendingCount(), 1);

    // Older than 30 minutes and still not found: given up.
    now = now.add(const Duration(minutes: 30));
    await box.flush();
    expect(await box.pendingCount(), 0);
    expect(requests, hasLength(4));
    box.dispose();
  });

  test('the "not_found" count survives an app restart', () async {
    answer = (_) => notFound(1);
    final first = outbox();
    await first.enqueue([seller]);
    await first.flush();
    await first.flush();
    first.dispose();

    now = now.add(const Duration(minutes: 31));
    final afterRestart = outbox();
    await afterRestart.flush();
    expect(await afterRestart.pendingCount(), 0);
    afterRestart.dispose();
  });

  test('other "retry" answers are never given up early', () async {
    final box = outbox();
    answer = (_) => results(['retry']);
    await box.enqueue([seller]);
    for (var i = 0; i < 5; i++) {
      now = now.add(const Duration(hours: 1));
      await box.flush();
    }
    expect(await box.pendingCount(), 1);
    box.dispose();
  });

  test(
    'an account switch while the ID token is fetched sends and deletes nothing',
    () async {
      final box = outbox(
        idToken: () async {
          uid = 'someoneElse'; // another user signed in meanwhile
          return 'token-of-someone-else';
        },
      );
      await box.enqueue([seller]);
      await box.flush();
      expect(requests, isEmpty);
      expect(await box.pendingCount(), 1);

      // Back to the right user: the request is still there and is sent.
      uid = 'buyerB';
      final sameUser = outbox();
      await sameUser.flush();
      expect(requests, hasLength(1));
      expect(await sameUser.pendingCount(), 0);
      box.dispose();
    },
  );

  test(
    'when phone storage fails, the request is still sent in this session',
    () async {
      final box = outbox(preferences: () async => _BrokenPreferences());
      answer = (_) => http.Response('down', 503);
      await box.enqueue([seller]);
      expect(await box.pendingCount(), 1);

      await box.flush(); // server down: kept in memory
      expect(await box.pendingCount(), 1);

      answer = (_) => results(['sent']);
      await box.flush();
      expect(requests, hasLength(2));
      expect(await box.pendingCount(), 0);

      // A refused Firestore write also removes an in-memory request.
      await box.enqueue([member]);
      await box.discard(member);
      expect(await box.pendingCount(), 0);
      box.dispose();
    },
  );
}
