import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:codeal/core/services/push_outbox.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';

/// One notification record that is about to be written.
@immutable
class PlannedNotification {
  const PlannedNotification({
    required this.recipientId,
    required this.documentId,
    required this.data,
    this.isAdminNotification = false,
  });

  /// Receiver uid. Empty for admin notifications (shared collection).
  final String recipientId;

  /// Fixed id built from the event. The same event always gives the same
  /// id, and `firestore.rules` refuses to overwrite an existing record,
  /// so an event can never be stored twice for the same person.
  final String documentId;

  /// Fields to write, without `createdAt` (added as server time).
  final Map<String, Object?> data;
  final bool isAdminNotification;

  @override
  String toString() => 'PlannedNotification($recipientId/$documentId)';
}

/// Reads and writes CoDeal notifications in Firestore.
///
/// Free Spark plan design: there is no server. The app of the user who
/// performed an action writes one record per receiver, right after the
/// action succeeded. `firestore.rules` checks every record against the real
/// group, promotion or user document, so records cannot be faked.
///
/// All `notify...` methods never throw: a failed notification is only
/// logged and can never undo or block the action that caused it.
class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore, PushOutbox? push})
    : _firestore = firestore,
      _push = push ?? PushOutbox.instance;

  final FirebaseFirestore? _firestore;

  /// Sends the phone push for each record written below (FCM, through the
  /// CoDeal push backend). Does nothing when no backend is configured.
  final PushOutbox _push;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  static const int pageSize = 50;

  static const _serverOnly = GetOptions(source: Source.server);

  // ---------------------------------------------------------------------------
  // Reading
  // ---------------------------------------------------------------------------

  Stream<List<AppNotification>> watchUserNotifications(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(pageSize)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppNotification.fromMap(doc.id, doc.data()))
              .toList(growable: false),
        );
  }

  Stream<List<AppNotification>> watchAdminNotifications(String adminId) {
    return _db
        .collection('admin_notifications')
        .orderBy('createdAt', descending: true)
        .limit(pageSize)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => AppNotification.fromAdminMap(
                  doc.id,
                  doc.data(),
                  adminId: adminId,
                ),
              )
              .toList(growable: false),
        );
  }

  Future<void> markAsRead(String uid, AppNotification notification) {
    if (notification.isAdminNotification) {
      return _db.collection('admin_notifications').doc(notification.id).update({
        'readBy': FieldValue.arrayUnion([uid]),
      });
    }
    return _db
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notification.id)
        .update({'read': true, 'readAt': FieldValue.serverTimestamp()});
  }

  Future<void> markAllAsRead(
    String uid,
    Iterable<AppNotification> notifications,
  ) async {
    final unread = notifications.where((n) => !n.read).toList();
    if (unread.isEmpty) return;
    final batch = _db.batch();
    for (final notification in unread) {
      if (notification.isAdminNotification) {
        batch.update(
          _db.collection('admin_notifications').doc(notification.id),
          {
            'readBy': FieldValue.arrayUnion([uid]),
          },
        );
      } else {
        batch.update(
          _db
              .collection('users')
              .doc(uid)
              .collection('notifications')
              .doc(notification.id),
          {'read': true, 'readAt': FieldValue.serverTimestamp()},
        );
      }
    }
    await batch.commit();
  }

  // ---------------------------------------------------------------------------
  // Writing. Call these only AFTER the main action has succeeded.
  // ---------------------------------------------------------------------------

  /// Notifies the people concerned by group events that just happened.
  ///
  /// The group and its promotion are read again from the server, so the
  /// records match the committed data that the security rules will see.
  Future<void> notifyGroupEvents({
    required String groupId,
    required String actorId,
    required List<NotificationType> types,
  }) async {
    try {
      final groupSnapshot = await _db
          .collection('groups')
          .doc(groupId)
          .get(_serverOnly);
      final group = groupSnapshot.data();
      if (group == null) return;
      final promotionId = group['promotionId'];
      if (promotionId is! String || promotionId.isEmpty) return;
      final promotionSnapshot = await _db
          .collection('promotions')
          .doc(promotionId)
          .get(_serverOnly);
      final sellerId = promotionSnapshot.data()?['sellerId']?.toString() ?? '';

      final plans = <PlannedNotification>[
        for (final type in types)
          ...planGroupNotifications(
            type: type,
            groupId: groupId,
            group: group,
            sellerId: sellerId,
            actorId: actorId,
          ),
      ];
      await _writeAll(plans);
    } catch (error) {
      debugPrint('[Notifications] group $groupId: $error');
    }
  }

  /// Notifies a seller that an admin hid or restored their promotion.
  Future<void> notifyPromotionModeration({
    required String promotionId,
    required String actorId,
  }) async {
    try {
      final snapshot = await _db
          .collection('promotions')
          .doc(promotionId)
          .get(_serverOnly);
      final data = snapshot.data();
      if (data == null) return;
      final plan = planPromotionNotification(
        promotionId: promotionId,
        promotion: data,
        actorId: actorId,
      );
      if (plan != null) await _writeAll([plan]);
    } catch (error) {
      debugPrint('[Notifications] promotion $promotionId: $error');
    }
  }

  /// Notifies a user that an admin suspended or reactivated their account.
  Future<void> notifyAccountStatus({
    required String userId,
    required String actorId,
  }) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .get(_serverOnly);
      final data = snapshot.data();
      if (data == null) return;
      final plan = planAccountNotification(
        userId: userId,
        user: data,
        actorId: actorId,
      );
      if (plan != null) await _writeAll([plan]);
    } catch (error) {
      debugPrint('[Notifications] account $userId: $error');
    }
  }

  /// Notifies all admins that a seller submitted business verification.
  Future<void> notifyVerificationSubmitted({required String sellerId}) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(sellerId)
          .get(_serverOnly);
      final data = snapshot.data();
      if (data == null) return;
      final plan = planVerificationNotification(
        sellerId: sellerId,
        seller: data,
      );
      if (plan != null) await _writeAll([plan]);
    } catch (error) {
      debugPrint('[Notifications] verification $sellerId: $error');
    }
  }

  Future<void> _writeAll(List<PlannedNotification> plans) async {
    // Push requests are saved before the writes start, so they survive the
    // app being closed while the writes are still syncing. A refused write
    // removes its request again (see PushOutbox).
    final pushTargets = {for (final plan in plans) plan: _pushTargetOf(plan)};
    await _push.enqueue(pushTargets.values.nonNulls);

    // One write per record (not one batch), so a refused record, for
    // example a duplicate, does not stop the others.
    await Future.wait(
      plans.map((plan) async {
        final reference = plan.isAdminNotification
            ? _db.collection('admin_notifications').doc(plan.documentId)
            : _db
                  .collection('users')
                  .doc(plan.recipientId)
                  .collection('notifications')
                  .doc(plan.documentId);
        try {
          await reference.set({
            ...plan.data,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (error) {
          // permission-denied is expected for duplicates.
          debugPrint('[Notifications] skipped $plan: $error');
          final target = pushTargets[plan];
          if (target != null) await _push.discard(target);
        }
      }),
    );

    unawaited(_push.flush());
  }

  static PushTarget? _pushTargetOf(PlannedNotification plan) {
    final actorId = plan.data['actorId'];
    if (actorId is! String || actorId.isEmpty) return null;
    return PushTarget(
      actorId: actorId,
      notificationId: plan.documentId,
      recipientId: plan.recipientId,
      admin: plan.isAdminNotification,
    );
  }

  // ---------------------------------------------------------------------------
  // Pure planning functions. They mirror firestore.rules and are unit tested
  // in test/notification_events_test.dart.
  // ---------------------------------------------------------------------------

  static List<PlannedNotification> planGroupNotifications({
    required NotificationType type,
    required String groupId,
    required Map<String, dynamic> group,
    required String sellerId,
    required String actorId,
  }) {
    final memberIds = <String>[
      for (final id in (group['memberIds'] as List? ?? const []))
        if (id is String) id,
    ];
    final status = group['status']?.toString() ?? '';
    final phase = group['lifecyclePhase']?.toString() ?? '';
    final creatorId = group['creatorId']?.toString() ?? '';
    final actorIsMember = memberIds.contains(actorId);
    final actorIsSeller = sellerId.isNotEmpty && actorId == sellerId;
    final stampedId =
        '${groupId}_${type.name}_${_millis(group['updatedAt']) ?? 0}';

    String? documentId;
    var receivers = <String>[];

    switch (type) {
      case NotificationType.groupCreated:
        if (actorId == creatorId && actorIsMember) {
          documentId = '${groupId}_groupCreated';
          receivers = [sellerId];
        }
      case NotificationType.memberJoined:
        final members = group['members'];
        final member = members is Map ? members[actorId] : null;
        final joinedAt = member is Map ? _millis(member['joinedAt']) : null;
        if (actorIsMember && joinedAt != null) {
          documentId = '${groupId}_memberJoined_${actorId}_$joinedAt';
          receivers = [...memberIds, sellerId];
        }
      case NotificationType.targetReached:
        if (status == 'targetReached' && actorIsMember) {
          documentId = stampedId;
          receivers = [...memberIds, sellerId];
        }
      case NotificationType.sellerConfirmed:
      case NotificationType.orderConfirmed:
      case NotificationType.preparing:
      case NotificationType.delivered:
      case NotificationType.completed:
        if (actorIsSeller && phase == type.name) {
          documentId = stampedId;
          receivers = memberIds;
        }
      case NotificationType.sellerRejected:
        if (actorIsSeller &&
            status == 'cancelled' &&
            phase == 'sellerRejected') {
          documentId = stampedId;
          receivers = memberIds;
        }
      case NotificationType.groupCancelled:
        final cancelledBy = group['cancelledBy']?.toString();
        final allowed =
            (cancelledBy == 'seller' && actorIsSeller) ||
            (cancelledBy == 'creator' && actorId == creatorId);
        if (status == 'cancelled' && phase != 'sellerRejected' && allowed) {
          documentId = stampedId;
          receivers = [...memberIds, sellerId];
        }
      case NotificationType.groupExpired:
        if (status == 'expired') {
          documentId = '${groupId}_groupExpired';
          receivers = [...memberIds, sellerId];
        }
      default:
        break;
    }

    if (documentId == null) return const [];

    final keepActor = type == NotificationType.groupExpired;
    final unique = <String>{
      for (final receiver in receivers)
        if (receiver.isNotEmpty && (keepActor || receiver != actorId)) receiver,
    };

    return [
      for (final receiver in unique)
        PlannedNotification(
          recipientId: receiver,
          documentId: documentId,
          data: {
            'type': type.name,
            'actorId': actorId,
            'groupId': groupId,
            'subject': group['name']?.toString() ?? '',
            'read': false,
          },
        ),
    ];
  }

  static PlannedNotification? planPromotionNotification({
    required String promotionId,
    required Map<String, dynamic> promotion,
    required String actorId,
  }) {
    final sellerId = promotion['sellerId']?.toString() ?? '';
    final moderatedAt = _millis(promotion['moderatedAt']);
    if (sellerId.isEmpty ||
        sellerId == actorId ||
        moderatedAt == null ||
        promotion['moderatedBy'] != actorId) {
      return null;
    }
    final type = switch (promotion['moderationStatus']) {
      'hidden' => NotificationType.promotionHidden,
      'active' => NotificationType.promotionRestored,
      _ => null,
    };
    if (type == null) return null;
    return PlannedNotification(
      recipientId: sellerId,
      documentId: '${promotionId}_${type.name}_$moderatedAt',
      data: {
        'type': type.name,
        'actorId': actorId,
        'promotionId': promotionId,
        'subject': promotion['title']?.toString() ?? '',
        'read': false,
      },
    );
  }

  static PlannedNotification? planAccountNotification({
    required String userId,
    required Map<String, dynamic> user,
    required String actorId,
  }) {
    if (userId == actorId) return null;
    final suspended = user['isSuspended'] == true;
    final type = suspended
        ? NotificationType.accountSuspended
        : NotificationType.accountReactivated;
    final stamp = _millis(suspended ? user['suspendedAt'] : user['updatedAt']);
    if (stamp == null) return null;
    return PlannedNotification(
      recipientId: userId,
      documentId: '${type.name}_$stamp',
      data: {
        'type': type.name,
        'actorId': actorId,
        'subject': '',
        'read': false,
      },
    );
  }

  static PlannedNotification? planVerificationNotification({
    required String sellerId,
    required Map<String, dynamic> seller,
  }) {
    final submittedAt = _millis(seller['verificationSubmittedAt']);
    if (seller['verificationState'] != 'inReview' || submittedAt == null) {
      return null;
    }
    return PlannedNotification(
      recipientId: '',
      documentId: 'verificationSubmitted_${sellerId}_$submittedAt',
      isAdminNotification: true,
      data: {
        'type': NotificationType.verificationSubmitted.name,
        'actorId': sellerId,
        'subject': seller['storeName']?.toString() ?? '',
        'readBy': const <String>[],
      },
    );
  }

  static int? _millis(Object? value) {
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    return null;
  }
}
