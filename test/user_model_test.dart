import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';

// The signed-in user's id must come from the Firestore document id (the
// Firebase Auth uid), never from the editable 'uid' field inside it.

void main() {
  test('the document id wins over a changed or missing uid field', () {
    final edited = UserModel.fromFirestore('realUid', {
      'uid': 'someoneElse',
      'fullName': 'Alice',
      'role': 'customer',
    });
    expect(edited.uid, 'realUid');
    expect(edited.fullName, 'Alice');

    final missing = UserModel.fromFirestore('realUid', {'role': 'seller'});
    expect(missing.uid, 'realUid');
  });

  test('profiles are never read from Firestore with fromMap', () {
    // fromMap trusts the stored field, so repositories must use
    // fromFirestore. This guards against the old pattern coming back.
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('user_model.dart')) continue;
      if (entity.readAsStringSync().contains('UserModel.fromMap(')) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
