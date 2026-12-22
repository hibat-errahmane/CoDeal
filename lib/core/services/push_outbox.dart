import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// One notification record whose phone push should be sent.
@immutable
class PushTarget {
  const PushTarget({
    required this.actorId,
    required this.notificationId,
    this.recipientId = '',
    this.admin = false,
  });

  /// The signed-in user who created the record (only their app may ask).
  final String actorId;
  final String notificationId;

  /// Owner of `users/{recipientId}/notifications/{notificationId}`.
  /// Empty for `admin_notifications` records.
  final String recipientId;
  final bool admin;

  String get key =>
      admin ? 'admin|$notificationId' : '$recipientId|$notificationId';

  Map<String, Object> toRequestItem() => admin
      ? {'admin': true, 'notificationId': notificationId}
      : {'recipientId': recipientId, 'notificationId': notificationId};

  @override
  bool operator ==(Object other) =>
      other is PushTarget && other.key == key && other.actorId == actorId;

  @override
  int get hashCode => Object.hash(key, actorId);
}

/// Asks the CoDeal push backend to send phone notifications for records
/// that were just written to Firestore, and retries when that fails.
///
/// Why an outbox: the sender may lose internet right after the action, or
/// the free Render server may still be waking up. Every request is first
/// saved on the phone (SharedPreferences) and only removed when the backend
/// answers. It is retried when the app starts or comes back to the
/// foreground, when the user signs in, and on a timer while the app is open.
///
/// Retrying does not resend to phones that already got the push: the
/// backend records each device's result in `push_receipts` and refuses
/// records older than 24 hours (see push_backend/README.md, "Delivery
/// guarantee").
///
/// Without `--dart-define=PUSH_BACKEND_URL=...` everything here is switched
/// off and the app behaves exactly as before.
class PushOutbox {
  PushOutbox({
    String? backendUrl,
    this._client,
    Future<String?> Function()? idToken,
    String? Function()? currentUid,
    DateTime Function()? clock,
    Future<SharedPreferences> Function()? preferences,
  }) : backendUrl = _trimSlash(backendUrl ?? _configuredUrl),
       _idToken = idToken ?? _firebaseIdToken,
       _currentUid = currentUid ?? _firebaseUid,
       _clock = clock ?? DateTime.now,
       _preferences = preferences ?? SharedPreferences.getInstance;

  static const String _configuredUrl = String.fromEnvironment(
    'PUSH_BACKEND_URL',
  );

  static final PushOutbox instance = PushOutbox();

  static const String storageKey = 'codeal_push_outbox_v1';

  /// The backend accepts records up to 24 h old; give up a bit earlier.
  static const Duration maxAge = Duration(hours: 23);

  /// Long enough for a free Render server to wake up (about a minute).
  static const Duration requestTimeout = Duration(seconds: 75);

  static const int _chunkSize = 50;
  static const int _maxEntries = 500;

  /// A record that still does not exist after this many "not_found"
  /// answers, and at least [notFoundGiveUpAge] after it was queued, will
  /// never exist (its Firestore write was refused while the app was
  /// closed), so its request is dropped instead of retried for 23 hours.
  static const int notFoundGiveUpCount = 3;
  static const Duration notFoundGiveUpAge = Duration(minutes: 30);

  final String backendUrl;
  final http.Client? _client;
  final Future<String?> Function() _idToken;
  final String? Function() _currentUid;
  final DateTime Function() _clock;
  final Future<SharedPreferences> Function() _preferences;

  Future<void> _lock = Future<void>.value();
  bool _flushing = false;
  bool _flushAgain = false;
  Timer? _retryTimer;
  int _failures = 0;

  /// Requests that could not be saved on the phone (storage error). They
  /// are still sent during this session, but would not survive a restart.
  final List<_Entry> _unsaved = [];

  bool get isEnabled => backendUrl.isNotEmpty;

  static String _trimSlash(String url) => url.trim().endsWith('/')
      ? url.trim().substring(0, url.trim().length - 1)
      : url.trim();

  static Future<String?> _firebaseIdToken() async =>
      FirebaseAuth.instance.currentUser?.getIdToken();

  static String? _firebaseUid() => FirebaseAuth.instance.currentUser?.uid;

  /// Saves [targets] BEFORE their Firestore writes start, so a request is
  /// not lost if the app is closed while the writes are still syncing.
  Future<void> enqueue(Iterable<PushTarget> targets) async {
    if (!isEnabled) return;
    final list = targets.toList();
    if (list.isEmpty) return;
    final now = _clock().millisecondsSinceEpoch;
    final saved = await _synchronized((entries) {
      final known = entries.map((e) => e.target.key).toSet();
      for (final target in list) {
        if (known.add(target.key)) {
          entries.add(_Entry(target, now));
        }
      }
      if (entries.length > _maxEntries) {
        entries.removeRange(0, entries.length - _maxEntries);
      }
    });
    if (!saved) {
      // Never block or fail the notification writes because of storage:
      // keep the requests in memory so the flush right after still sends.
      final known = _unsaved.map((e) => e.target.key).toSet();
      for (final target in list) {
        if (known.add(target.key)) _unsaved.add(_Entry(target, now));
      }
    }
  }

  /// Removes a target whose Firestore write was refused (for example a
  /// duplicate that another phone already created).
  Future<void> discard(PushTarget target) async {
    if (!isEnabled) return;
    _unsaved.removeWhere((e) => e.target.key == target.key);
    await _synchronized((entries) {
      entries.removeWhere((e) => e.target.key == target.key);
    });
  }

  /// Wakes the free Render server early, so the first push of a session is
  /// not delayed by its start-up. Fire and forget.
  void warmUp() {
    if (!isEnabled) return;
    unawaited(
      _http((client) => client.get(Uri.parse('$backendUrl/health')))
          .timeout(requestTimeout)
          .then<void>((_) {})
          .catchError((Object _) {}),
    );
  }

  /// Sends every waiting request of the signed-in user. Never throws.
  Future<void> flush() async {
    if (!isEnabled) return;
    if (_flushing) {
      // New requests arrived during a running flush: send them right after.
      _flushAgain = true;
      return;
    }
    _flushing = true;
    _flushAgain = false;
    var keepRetrying = false;
    try {
      final uid = _currentUid();
      if (uid == null) return;

      final oldest = _clock().subtract(maxAge).millisecondsSinceEpoch;
      final waiting = <_Entry>[];
      await _synchronized((entries) {
        entries.removeWhere((e) => e.queuedAt < oldest);
        waiting.addAll(entries.where((e) => e.target.actorId == uid));
      });
      _unsaved.removeWhere((e) => e.queuedAt < oldest);
      final stored = waiting.map((e) => e.target.key).toSet();
      waiting.addAll(
        _unsaved.where(
          (e) => e.target.actorId == uid && !stored.contains(e.target.key),
        ),
      );
      if (waiting.isEmpty) {
        _failures = 0;
        return;
      }

      final token = await _idToken();
      if (token == null) return;
      // The token must belong to the user whose requests are being sent.
      // If the account changed meanwhile, send nothing: the backend would
      // refuse every request as "not_actor" and they would be lost.
      if (_currentUid() != uid) return;

      for (var i = 0; i < waiting.length; i += _chunkSize) {
        final chunk = waiting.sublist(
          i,
          math.min(i + _chunkSize, waiting.length),
        );
        final answer = await _send(chunk, token);
        if (answer == null) {
          keepRetrying = true;
          break; // offline or server down: try the rest later
        }
        final finished = {...answer.done, ..._givenUp(chunk, answer.notFound)};
        await _synchronized((entries) {
          entries.removeWhere((e) => finished.contains(e.target.key));
          for (final e in entries) {
            if (answer.notFound.contains(e.target.key)) e.notFound += 1;
          }
        });
        _unsaved.removeWhere((e) => finished.contains(e.target.key));
        for (final e in _unsaved) {
          if (answer.notFound.contains(e.target.key)) e.notFound += 1;
        }
        if (finished.length < chunk.length) keepRetrying = true;
      }
      _failures = keepRetrying ? _failures + 1 : 0;
    } catch (error) {
      keepRetrying = true;
      _failures += 1;
      debugPrint('[Push] flush failed: $error');
    } finally {
      _flushing = false;
      if (_flushAgain && !keepRetrying) {
        unawaited(flush());
      } else if (keepRetrying) {
        _scheduleRetry();
      }
    }
  }

  /// Keys of [chunk] entries that just got another "not_found" and have
  /// now reached the give-up limit.
  Set<String> _givenUp(List<_Entry> chunk, Set<String> notFound) {
    final now = _clock().millisecondsSinceEpoch;
    return {
      for (final e in chunk)
        if (notFound.contains(e.target.key) &&
            e.notFound + 1 >= notFoundGiveUpCount &&
            now - e.queuedAt >= notFoundGiveUpAge.inMilliseconds)
          e.target.key,
    };
  }

  /// Returns the finished keys (sent, duplicate or permanently refused) and
  /// the keys answered "not_found", or null when the whole request should
  /// be retried.
  Future<_Answer?> _send(List<_Entry> chunk, String token) async {
    try {
      final response = await _http(
        (client) => client.post(
          Uri.parse('$backendUrl/push'),
          headers: {
            'content-type': 'application/json',
            'authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'items': [for (final e in chunk) e.target.toRequestItem()],
          }),
        ),
      ).timeout(requestTimeout);

      if (response.statusCode == 400) {
        // Malformed request: retrying would never help.
        debugPrint('[Push] backend refused the request: ${response.body}');
        return _Answer(chunk.map((e) => e.target.key).toSet(), const {});
      }
      if (response.statusCode != 200) {
        debugPrint('[Push] backend answered ${response.statusCode}');
        return null;
      }

      final decoded = jsonDecode(response.body);
      final results = decoded is Map ? decoded['results'] : null;
      if (results is! List) return null;

      final done = <String>{};
      final notFound = <String>{};
      for (var i = 0; i < results.length && i < chunk.length; i++) {
        final result = results[i];
        final status = result is Map ? result['status'] : null;
        if (status != 'retry') {
          done.add(chunk[i].target.key);
        } else if (result is Map && result['reason'] == 'not_found') {
          notFound.add(chunk[i].target.key);
        }
        if (status == 'rejected') {
          debugPrint(
            '[Push] ${chunk[i].target.key} refused: ${result['reason']}',
          );
        }
      }
      return _Answer(done, notFound);
    } catch (error) {
      debugPrint('[Push] request failed: $error');
      return null;
    }
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    // 30 s, 1 min, 2 min, 4 min, 8 min, then every 10 min.
    final seconds = math.min(
      600,
      30 * math.pow(2, math.max(0, _failures - 1)).toInt(),
    );
    _retryTimer = Timer(Duration(seconds: seconds), () => unawaited(flush()));
  }

  /// Number of waiting requests (all users). For tests and debugging.
  Future<int> pendingCount() async {
    final keys = <String>{};
    await _synchronized(
      (entries) => keys.addAll(entries.map((e) => e.target.key)),
    );
    keys.addAll(_unsaved.map((e) => e.target.key));
    return keys.length;
  }

  void dispose() {
    _retryTimer?.cancel();
  }

  Future<T> _http<T>(Future<T> Function(http.Client client) run) async {
    final injected = _client;
    if (injected != null) return run(injected);
    final client = http.Client();
    try {
      return await run(client);
    } finally {
      client.close();
    }
  }

  /// Runs [change] on the stored list, one change at a time. Returns false
  /// when the list could not be read or saved; never throws.
  Future<bool> _synchronized(void Function(List<_Entry> entries) change) {
    final next = _lock.then((_) async {
      try {
        final prefs = await _preferences();
        final entries = _decode(prefs.getString(storageKey));
        final before = jsonEncode(entries.map((e) => e.toJson()).toList());
        change(entries);
        final after = jsonEncode(entries.map((e) => e.toJson()).toList());
        if (after != before && !await prefs.setString(storageKey, after)) {
          debugPrint('[Push] outbox storage error: could not save');
          return false;
        }
        return true;
      } catch (error) {
        debugPrint('[Push] outbox storage error: $error');
        return false;
      }
    });
    _lock = next.then<void>((_) {});
    return next;
  }

  static List<_Entry> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return <_Entry>[];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return <_Entry>[];
      return [
        for (final item in list)
          if (item is Map) ?_Entry.fromJson(item),
      ];
    } catch (_) {
      return <_Entry>[];
    }
  }
}

class _Answer {
  const _Answer(this.done, this.notFound);

  final Set<String> done;
  final Set<String> notFound;
}

class _Entry {
  _Entry(this.target, this.queuedAt, {this.notFound = 0});

  final PushTarget target;
  final int queuedAt;

  /// How many times the backend answered "not_found" for this record.
  int notFound;

  Map<String, Object> toJson() => {
    'a': target.actorId,
    'n': target.notificationId,
    'r': target.recipientId,
    if (target.admin) 'admin': true,
    't': queuedAt,
    if (notFound > 0) 'nf': notFound,
  };

  static _Entry? fromJson(Map<dynamic, dynamic> json) {
    final actor = json['a'];
    final id = json['n'];
    final queuedAt = json['t'];
    if (actor is! String || id is! String || queuedAt is! int) return null;
    return _Entry(
      PushTarget(
        actorId: actor,
        notificationId: id,
        recipientId: json['r'] is String ? json['r'] as String : '',
        admin: json['admin'] == true,
      ),
      queuedAt,
      // Entries saved by older app versions have no counter yet.
      notFound: json['nf'] is int ? json['nf'] as int : 0,
    );
  }
}
