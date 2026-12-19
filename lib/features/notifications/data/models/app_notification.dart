import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'package:codeal/l10n/app_localizations.dart';

/// Every kind of notification CoDeal can create.
///
/// The `name` of each value is stored in Firestore (`type` field) and is
/// also checked by `firestore.rules`, so do not rename them.
enum NotificationType {
  // Buyer <-> seller (group events)
  groupCreated,
  memberJoined,
  targetReached,
  sellerConfirmed,
  sellerRejected,
  orderConfirmed,
  preparing,
  delivered,
  completed,
  groupCancelled,
  groupExpired,

  // Admin -> seller
  promotionHidden,
  promotionRestored,
  accountSuspended,
  accountReactivated,

  // Seller -> admin
  verificationSubmitted,

  /// A type this version of the app does not know (for example written by
  /// a newer version). Shown with a generic text.
  unknown;

  static NotificationType fromName(Object? value) {
    for (final type in values) {
      if (type.name == value) return type;
    }
    return unknown;
  }

  bool get isGroupEvent => const {
    groupCreated,
    memberJoined,
    targetReached,
    sellerConfirmed,
    sellerRejected,
    orderConfirmed,
    preparing,
    delivered,
    completed,
    groupCancelled,
    groupExpired,
  }.contains(this);
}

/// Where tapping a notification should take the user.
enum NotificationTarget {
  group,
  sellerPromotions,
  sellerAccount,
  adminSellers,
  none,
}

/// One notification shown in the notification center.
///
/// Personal notifications live in `users/{uid}/notifications/{id}`.
/// Admin notifications live in `admin_notifications/{id}`; for those
/// [read] means "read by the admin who is looking at it".
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.actorId,
    required this.subject,
    this.groupId,
    this.promotionId,
    this.createdAt,
    this.read = false,
    this.isAdminNotification = false,
  });

  final String id;
  final NotificationType type;
  final String actorId;

  /// Group name or promotion title, copied from the real document and
  /// checked by the security rules. Empty for account notifications.
  final String subject;
  final String? groupId;
  final String? promotionId;
  final DateTime? createdAt;
  final bool read;
  final bool isAdminNotification;

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      type: NotificationType.fromName(map['type']),
      actorId: map['actorId']?.toString() ?? '',
      subject: map['subject']?.toString() ?? '',
      groupId: map['groupId'] as String?,
      promotionId: map['promotionId'] as String?,
      createdAt: _readDate(map['createdAt']),
      read: map['read'] == true,
    );
  }

  /// Reads an `admin_notifications` record for the admin [adminId].
  factory AppNotification.fromAdminMap(
    String id,
    Map<String, dynamic> map, {
    required String adminId,
  }) {
    final readBy = map['readBy'];
    return AppNotification(
      id: id,
      type: NotificationType.fromName(map['type']),
      actorId: map['actorId']?.toString() ?? '',
      subject: map['subject']?.toString() ?? '',
      createdAt: _readDate(map['createdAt']),
      read: readBy is List && readBy.contains(adminId),
      isAdminNotification: true,
    );
  }

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      type: type,
      actorId: actorId,
      subject: subject,
      groupId: groupId,
      promotionId: promotionId,
      createdAt: createdAt,
      read: read ?? this.read,
      isAdminNotification: isAdminNotification,
    );
  }

  NotificationTarget get target {
    if (type.isGroupEvent && groupId != null && groupId!.isNotEmpty) {
      return NotificationTarget.group;
    }
    return switch (type) {
      NotificationType.promotionHidden ||
      NotificationType.promotionRestored => NotificationTarget.sellerPromotions,
      NotificationType.accountSuspended ||
      NotificationType.accountReactivated => NotificationTarget.sellerAccount,
      NotificationType.verificationSubmitted => NotificationTarget.adminSellers,
      _ => NotificationTarget.none,
    };
  }

  /// Small map used as the payload of a phone notification, so a tap can
  /// open the right screen.
  Map<String, String> toPayload() => {
    'id': id,
    'type': type.name,
    'groupId': ?groupId,
    'promotionId': ?promotionId,
    'admin': isAdminNotification ? '1' : '0',
  };

  factory AppNotification.fromPayload(Map<String, dynamic> payload) {
    return AppNotification(
      id: payload['id']?.toString() ?? '',
      type: NotificationType.fromName(payload['type']),
      actorId: '',
      subject: '',
      groupId: payload['groupId']?.toString(),
      promotionId: payload['promotionId']?.toString(),
      isAdminNotification: payload['admin'] == '1',
    );
  }

  String title(AppLocalizations l10n) => switch (type) {
    NotificationType.groupCreated => l10n.notifGroupCreatedTitle,
    NotificationType.memberJoined => l10n.notifMemberJoinedTitle,
    NotificationType.targetReached => l10n.notifTargetReachedTitle,
    NotificationType.sellerConfirmed => l10n.notifSellerConfirmedTitle,
    NotificationType.sellerRejected => l10n.notifSellerRejectedTitle,
    NotificationType.orderConfirmed => l10n.notifOrderConfirmedTitle,
    NotificationType.preparing => l10n.notifPreparingTitle,
    NotificationType.delivered => l10n.notifDeliveredTitle,
    NotificationType.completed => l10n.notifCompletedTitle,
    NotificationType.groupCancelled => l10n.notifGroupCancelledTitle,
    NotificationType.groupExpired => l10n.notifGroupExpiredTitle,
    NotificationType.promotionHidden => l10n.notifPromotionHiddenTitle,
    NotificationType.promotionRestored => l10n.notifPromotionRestoredTitle,
    NotificationType.accountSuspended => l10n.notifAccountSuspendedTitle,
    NotificationType.accountReactivated => l10n.notifAccountReactivatedTitle,
    NotificationType.verificationSubmitted =>
      l10n.notifVerificationSubmittedTitle,
    NotificationType.unknown => l10n.notifUnknownTitle,
  };

  String message(AppLocalizations l10n) => switch (type) {
    NotificationType.groupCreated => l10n.notifGroupCreatedBody(subject),
    NotificationType.memberJoined => l10n.notifMemberJoinedBody(subject),
    NotificationType.targetReached => l10n.notifTargetReachedBody(subject),
    NotificationType.sellerConfirmed => l10n.notifSellerConfirmedBody(subject),
    NotificationType.sellerRejected => l10n.notifSellerRejectedBody(subject),
    NotificationType.orderConfirmed => l10n.notifOrderConfirmedBody(subject),
    NotificationType.preparing => l10n.notifPreparingBody(subject),
    NotificationType.delivered => l10n.notifDeliveredBody(subject),
    NotificationType.completed => l10n.notifCompletedBody(subject),
    NotificationType.groupCancelled => l10n.notifGroupCancelledBody(subject),
    NotificationType.groupExpired => l10n.notifGroupExpiredBody(subject),
    NotificationType.promotionHidden => l10n.notifPromotionHiddenBody(subject),
    NotificationType.promotionRestored => l10n.notifPromotionRestoredBody(
      subject,
    ),
    NotificationType.accountSuspended => l10n.notifAccountSuspendedBody,
    NotificationType.accountReactivated => l10n.notifAccountReactivatedBody,
    NotificationType.verificationSubmitted =>
      l10n.notifVerificationSubmittedBody(subject),
    NotificationType.unknown => l10n.notifUnknownBody,
  };

  static DateTime? _readDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    type,
    actorId,
    subject,
    groupId,
    promotionId,
    createdAt,
    read,
    isAdminNotification,
  ];
}
