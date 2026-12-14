import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_notification.dart';

abstract class NotificationStore {
  Stream<List<AppNotification>> watchNotifications(String uid);
  Future<void> markRead(String uid, String notificationId);
  Future<void> markAllRead(String uid);
}

class NotificationRepository implements NotificationStore {
  final FirebaseFirestore _firestore;
  NotificationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _firestore.collection('users').doc(uid).collection('notifications');

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(AppNotification.fromDoc).toList());
  }

  @override
  Future<void> markRead(String uid, String notificationId) async {
    await _col(uid).doc(notificationId).update({'isRead': true});
  }

  @override
  Future<void> markAllRead(String uid) async {
    final unread = await _col(uid).where('isRead', isEqualTo: false).get();
    final batch = _firestore.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    if (unread.docs.isNotEmpty) {
      await batch.commit();
    }
  }

  Future<void> addNotification(
    String uid, {
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic> data = const {},
  }) async {
    await _col(uid).add({
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
      'data': data,
    });
  }
}
