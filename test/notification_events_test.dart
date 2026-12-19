import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/l10n/app_localizations_en.dart';

// These tests check "who gets notified" and "which id is used" for every
// event. The same conditions are enforced by firestore.rules, which are
// tested separately in firestore_rules_test/.

const joinedA = 1700000000000;
const joinedB = 1700000100000;
const updated = 1700000200000;

Map<String, dynamic> groupData({
  String status = 'forming',
  String? phase,
  String? cancelledBy,
  int joinedAtB = joinedB,
}) => {
  'promotionId': 'p1',
  'name': 'Rice friends',
  'creatorId': 'buyerA',
  'memberIds': ['buyerA', 'buyerB'],
  'members': {
    'buyerA': {
      'qty': 3,
      'joinedAt': Timestamp.fromMillisecondsSinceEpoch(joinedA),
    },
    'buyerB': {
      'qty': 2,
      'joinedAt': Timestamp.fromMillisecondsSinceEpoch(joinedAtB),
    },
  },
  'status': status,
  'lifecyclePhase': ?phase,
  'cancelledBy': ?cancelledBy,
  'updatedAt': Timestamp.fromMillisecondsSinceEpoch(updated),
};

List<PlannedNotification> plan(
  NotificationType type,
  Map<String, dynamic> data, {
  required String actor,
}) => NotificationRepository.planGroupNotifications(
  type: type,
  groupId: 'g1',
  group: data,
  sellerId: 'seller1',
  actorId: actor,
);

Set<String> receivers(List<PlannedNotification> plans) =>
    plans.map((p) => p.recipientId).toSet();

void main() {
  group('group events', () {
    test('buyer joined: seller and other members, not the joiner', () {
      final plans = plan(
        NotificationType.memberJoined,
        groupData(),
        actor: 'buyerB',
      );
      expect(receivers(plans), {'seller1', 'buyerA'});
      expect(plans.first.documentId, 'g1_memberJoined_buyerB_$joinedB');
      expect(plans.first.data, {
        'type': 'memberJoined',
        'actorId': 'buyerB',
        'groupId': 'g1',
        'subject': 'Rice friends',
        'read': false,
      });
    });

    test('leaving and rejoining gives a new id, the same join the same id', () {
      final first = plan(
        NotificationType.memberJoined,
        groupData(),
        actor: 'buyerB',
      );
      final again = plan(
        NotificationType.memberJoined,
        groupData(),
        actor: 'buyerB',
      );
      final rejoined = plan(
        NotificationType.memberJoined,
        groupData(joinedAtB: joinedB + 60000),
        actor: 'buyerB',
      );
      expect(again.first.documentId, first.first.documentId);
      expect(rejoined.first.documentId, isNot(first.first.documentId));
    });

    test('a non-member cannot announce a join', () {
      expect(
        plan(NotificationType.memberJoined, groupData(), actor: 'buyerC'),
        isEmpty,
      );
    });

    test('target reached only when status is targetReached', () {
      expect(
        plan(NotificationType.targetReached, groupData(), actor: 'buyerB'),
        isEmpty,
      );
      final plans = plan(
        NotificationType.targetReached,
        groupData(status: 'targetReached'),
        actor: 'buyerB',
      );
      expect(receivers(plans), {'seller1', 'buyerA'});
      expect(plans.first.documentId, 'g1_targetReached_$updated');
    });

    test('seller decisions go to all members, only from the seller', () {
      final confirmed = groupData(
        status: 'targetReached',
        phase: 'sellerConfirmed',
      );
      final plans = plan(
        NotificationType.sellerConfirmed,
        confirmed,
        actor: 'seller1',
      );
      expect(receivers(plans), {'buyerA', 'buyerB'});
      expect(plans.first.documentId, 'g1_sellerConfirmed_$updated');
      expect(
        plan(NotificationType.sellerConfirmed, confirmed, actor: 'buyerA'),
        isEmpty,
      );
      expect(
        plan(NotificationType.sellerConfirmed, groupData(), actor: 'seller1'),
        isEmpty,
      );
    });

    test('order phases must match the real phase', () {
      final preparing = groupData(phase: 'preparing');
      expect(
        plan(NotificationType.preparing, preparing, actor: 'seller1'),
        hasLength(2),
      );
      expect(
        plan(NotificationType.delivered, preparing, actor: 'seller1'),
        isEmpty,
      );
    });

    test('rejection and cancellation', () {
      final rejected = groupData(
        status: 'cancelled',
        phase: 'sellerRejected',
        cancelledBy: 'seller',
      );
      expect(
        receivers(
          plan(NotificationType.sellerRejected, rejected, actor: 'seller1'),
        ),
        {'buyerA', 'buyerB'},
      );
      expect(
        plan(NotificationType.groupCancelled, rejected, actor: 'seller1'),
        isEmpty,
      );

      final byCreator = groupData(
        status: 'cancelled',
        phase: 'cancelled',
        cancelledBy: 'creator',
      );
      expect(
        receivers(
          plan(NotificationType.groupCancelled, byCreator, actor: 'buyerA'),
        ),
        {'seller1', 'buyerB'},
      );
      expect(
        plan(NotificationType.groupCancelled, byCreator, actor: 'buyerB'),
        isEmpty,
      );
    });

    test('expiry notifies everybody, including the app that detected it', () {
      final plans = plan(
        NotificationType.groupExpired,
        groupData(status: 'expired'),
        actor: 'buyerA',
      );
      expect(receivers(plans), {'seller1', 'buyerA', 'buyerB'});
      expect(plans.first.documentId, 'g1_groupExpired');
    });

    test('group created notifies the seller only', () {
      final plans = plan(
        NotificationType.groupCreated,
        groupData(),
        actor: 'buyerA',
      );
      expect(receivers(plans), {'seller1'});
      expect(plans.first.documentId, 'g1_groupCreated');
      expect(
        plan(NotificationType.groupCreated, groupData(), actor: 'buyerB'),
        isEmpty,
      );
    });
  });

  group('admin and account events', () {
    test('promotion hidden and restored', () {
      final hidden = NotificationRepository.planPromotionNotification(
        promotionId: 'p1',
        actorId: 'admin1',
        promotion: {
          'sellerId': 'seller1',
          'title': 'Rice 25kg',
          'moderationStatus': 'hidden',
          'moderatedBy': 'admin1',
          'moderatedAt': Timestamp.fromMillisecondsSinceEpoch(updated),
        },
      )!;
      expect(hidden.recipientId, 'seller1');
      expect(hidden.documentId, 'p1_promotionHidden_$updated');
      expect(hidden.data['type'], 'promotionHidden');

      final notByThisAdmin = NotificationRepository.planPromotionNotification(
        promotionId: 'p1',
        actorId: 'admin2',
        promotion: {
          'sellerId': 'seller1',
          'moderationStatus': 'active',
          'moderatedBy': 'admin1',
          'moderatedAt': Timestamp.fromMillisecondsSinceEpoch(updated),
        },
      );
      expect(notByThisAdmin, isNull);
    });

    test('account suspended and reactivated', () {
      final suspended = NotificationRepository.planAccountNotification(
        userId: 'seller1',
        actorId: 'admin1',
        user: {
          'isSuspended': true,
          'suspendedAt': Timestamp.fromMillisecondsSinceEpoch(updated),
        },
      )!;
      expect(suspended.documentId, 'accountSuspended_$updated');

      final reactivated = NotificationRepository.planAccountNotification(
        userId: 'seller1',
        actorId: 'admin1',
        user: {
          'isSuspended': false,
          'updatedAt': Timestamp.fromMillisecondsSinceEpoch(updated + 1),
        },
      )!;
      expect(reactivated.documentId, 'accountReactivated_${updated + 1}');
    });

    test('verification submitted goes to the shared admin collection', () {
      final planned = NotificationRepository.planVerificationNotification(
        sellerId: 'seller1',
        seller: {
          'storeName': 'Sam Store',
          'verificationState': 'inReview',
          'verificationSubmittedAt': Timestamp.fromMillisecondsSinceEpoch(
            updated,
          ),
        },
      )!;
      expect(planned.isAdminNotification, isTrue);
      expect(planned.documentId, 'verificationSubmitted_seller1_$updated');
      expect(planned.data['readBy'], isEmpty);

      expect(
        NotificationRepository.planVerificationNotification(
          sellerId: 'seller1',
          seller: {'verificationState': 'unverified'},
        ),
        isNull,
      );
    });
  });

  group('AppNotification', () {
    test('reads Firestore data and builds text', () {
      final n = AppNotification.fromMap('n1', {
        'type': 'memberJoined',
        'actorId': 'buyerB',
        'groupId': 'g1',
        'subject': 'Rice friends',
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(updated),
        'read': false,
      });
      final l10n = AppLocalizationsEn();
      expect(n.type, NotificationType.memberJoined);
      expect(n.target, NotificationTarget.group);
      expect(n.title(l10n), 'New member joined');
      expect(n.message(l10n), 'A buyer joined "Rice friends".');
      expect(n.createdAt, DateTime.fromMillisecondsSinceEpoch(updated));
    });

    test('admin read status is per admin', () {
      final data = {
        'type': 'verificationSubmitted',
        'actorId': 'seller1',
        'subject': 'Sam Store',
        'readBy': ['admin1'],
      };
      expect(
        AppNotification.fromAdminMap('a', data, adminId: 'admin1').read,
        isTrue,
      );
      expect(
        AppNotification.fromAdminMap('a', data, adminId: 'admin2').read,
        isFalse,
      );
    });

    test('tap targets', () {
      AppNotification of(String type, {String? groupId}) =>
          AppNotification.fromMap('x', {'type': type, 'groupId': groupId});
      expect(
        of('sellerConfirmed', groupId: 'g1').target,
        NotificationTarget.group,
      );
      expect(of('promotionHidden').target, NotificationTarget.sellerPromotions);
      expect(of('accountSuspended').target, NotificationTarget.sellerAccount);
      expect(
        of('verificationSubmitted').target,
        NotificationTarget.adminSellers,
      );
      expect(of('somethingNew').type, NotificationType.unknown);
      expect(of('somethingNew').target, NotificationTarget.none);
    });

    test('payload round trip keeps what a tap needs', () {
      const original = AppNotification(
        id: 'g1_sellerConfirmed_1',
        type: NotificationType.sellerConfirmed,
        actorId: 'seller1',
        subject: 'Rice friends',
        groupId: 'g1',
      );
      final copy = AppNotification.fromPayload(original.toPayload());
      expect(copy.id, original.id);
      expect(copy.type, original.type);
      expect(copy.groupId, 'g1');
      expect(copy.isAdminNotification, isFalse);
    });
  });
}
