import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:codeal/core/services/notification_service.dart';

// Checks that this phone's FCM token is moved, not shared, when another
// account signs in, and that tokens are not written to the log in full.

void main() {
  late List<String> calls;
  late bool deleteFails;
  var tokenNumber = 0;

  PushTokenOwnership ownership() => PushTokenOwnership(
    deleteToken: () async {
      calls.add('delete');
      if (deleteFails) throw Exception('offline');
      tokenNumber += 1;
    },
    getToken: () async {
      calls.add('get');
      return 'token-$tokenNumber';
    },
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls = [];
    deleteFails = false;
    tokenNumber = 0;
  });

  test('the first registration on this phone takes a fresh token', () async {
    // Unknown owner (new install, or the first start after this update):
    // the token may still be saved on another account, so it is replaced.
    final owner = ownership();
    expect(await owner.tokenFor('userA'), 'token-1');
    expect(calls, ['delete', 'get']);
  });

  test('the same account keeps its token', () async {
    final owner = ownership();
    await owner.tokenFor('userA');
    await owner.markSavedFor('userA');
    calls.clear();

    expect(await ownership().tokenFor('userA'), 'token-1');
    expect(calls, ['get']);
  });

  test('another account gets a new token, never the previous one', () async {
    final owner = ownership();
    final tokenA = await owner.tokenFor('userA');
    await owner.markSavedFor('userA');
    calls.clear();

    final tokenB = await ownership().tokenFor('userB');
    expect(calls, ['delete', 'get']);
    expect(tokenB, isNot(tokenA));
  });

  test('if the old token cannot be deleted, no token is handed out', () async {
    final owner = ownership();
    await owner.tokenFor('userA');
    await owner.markSavedFor('userA');
    calls.clear();
    deleteFails = true;

    await expectLater(ownership().tokenFor('userB'), throwsException);
    expect(calls, ['delete']); // getToken() was never reached

    // The owner is still userA, so the next try deletes again.
    deleteFails = false;
    calls.clear();
    await ownership().tokenFor('userB');
    expect(calls, ['delete', 'get']);
  });

  test('a token is never logged in full', () {
    const token = 'dGhpcy1pcy1hLWxvbmctZmNtLXRva2VuOkFQQTkxYkhUeXl6';
    final shown = redactToken(token);
    expect(shown, '***${token.substring(token.length - 6)}');
    expect(shown.contains(token.substring(0, 20)), isFalse);
    expect(redactToken('abc'), '***');
  });
}
