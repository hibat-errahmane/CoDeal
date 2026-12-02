import 'package:cloud_firestore/cloud_firestore.dart';

import 'promotion_rules.dart';

enum BuyingGroupStatus { open, targetReached, expired, cancelled }

enum GroupCancellationSource { creator, seller }

enum ParticipantStatus { active, left }

enum GroupLifecyclePhase {
  forming,
  targetReached,
  awaitingSeller,
  sellerConfirmed,
  sellerRejected,
  orderConfirmed,
  preparing,
  delivered,
  completed,
  cancelled,
  expired,
}

class GroupChatMessage {
  const GroupChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.isSystem = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isSystem;
}

class GroupActor {
  const GroupActor({required this.id, required this.name});

  final String id;
  final String name;
}

class GroupParticipant {
  const GroupParticipant({
    required this.userId,
    required this.userName,
    required this.quantity,
    required this.joinedAt,
    this.status = ParticipantStatus.active,
    this.avatar,
    this.isCreator = false,
  });

  final String userId;
  final String userName;
  final int quantity;
  final DateTime joinedAt;
  final ParticipantStatus status;
  final String? avatar;
  final bool isCreator;

  GroupParticipant copyWith({
    int? quantity,
    ParticipantStatus? status,
    String? avatar,
    bool? isCreator,
  }) => GroupParticipant(
    userId: userId,
    userName: userName,
    quantity: quantity ?? this.quantity,
    joinedAt: joinedAt,
    status: status ?? this.status,
    avatar: avatar ?? this.avatar,
    isCreator: isCreator ?? this.isCreator,
  );
}

class BuyingGroup {
  BuyingGroup({
    required this.id,
    required this.promotionId,
    required this.name,
    required this.creatorId,
    required this.targetQuantity,
    required this.deadline,
    required List<GroupParticipant> participants,
    this.cancelledBy,
    this.targetParticipants = 6,
    this.creatorName = 'Group creator',
    this.location = 'Alger Centre, Alger',
    this.deliveryAvailable = true,
    this.isBuyerRequest = false,
    this.unitPrice = 15000,
    this.originalPrice = 22500,
    this.lifecyclePhase,
    List<GroupChatMessage>? messages,
  }) : participants = List.unmodifiable(participants),
       messages = List.unmodifiable(messages ?? const []);

  final String id;
  final String promotionId;
  final String name;
  final String creatorId;
  final int targetQuantity;
  final DateTime? deadline;
  final List<GroupParticipant> participants;
  final GroupCancellationSource? cancelledBy;
  final int targetParticipants;
  final String creatorName;
  final String location;
  final bool deliveryAvailable;
  final bool isBuyerRequest;
  final int unitPrice;
  final int originalPrice;
  final GroupLifecyclePhase? lifecyclePhase;
  final List<GroupChatMessage> messages;

  factory BuyingGroup.fromMap(String id, Map<String, dynamic> map) {
    final creatorId = _stringValue(map['creatorId']);
    final rawMembers = map['members'];
    final participants = <GroupParticipant>[];

    if (rawMembers is Map) {
      for (final entry in rawMembers.entries) {
        if (entry.value is! Map) continue;
        final member = Map<String, dynamic>.from(entry.value as Map);
        final quantity = _intValue(member['qty']);
        participants.add(
          GroupParticipant(
            userId: entry.key.toString(),
            userName: _stringValue(
              member['userName'],
              fallback: 'Group member',
            ),
            quantity: quantity,
            joinedAt: _dateValue(member['joinedAt']) ?? DateTime.now(),
            status: quantity > 0
                ? ParticipantStatus.active
                : ParticipantStatus.left,
            avatar: _nullableString(member['avatar']),
            isCreator: entry.key == creatorId,
          ),
        );
      }
    }

    final cancellationSource = switch (map['cancelledBy']) {
      'creator' => GroupCancellationSource.creator,
      'seller' => GroupCancellationSource.seller,
      _ => null,
    };
    final cancelledBy =
        cancellationSource ??
        (map['status'] == 'cancelled' ? GroupCancellationSource.creator : null);

    return BuyingGroup(
      id: id,
      promotionId: _stringValue(map['promotionId']),
      name: _stringValue(map['name'], fallback: 'Buying group'),
      creatorId: creatorId,
      creatorName: _stringValue(map['creatorName'], fallback: 'Group creator'),
      targetQuantity: _intValue(map['targetUnits'] ?? map['targetQuantity']),
      targetParticipants: _intValue(
        map['participantGoal'] ?? map['targetParticipants'],
        fallback: 6,
      ),
      deadline: _dateValue(map['deadline']),
      participants: participants,
      cancelledBy: cancelledBy,
      location: _stringValue(map['location'], fallback: 'Alger Centre, Alger'),
      deliveryAvailable: map['deliveryAvailable'] is bool
          ? map['deliveryAvailable'] as bool
          : true,
      isBuyerRequest: map['isBuyerRequest'] == true,
      unitPrice: _intValue(map['unitPrice'], fallback: 15000),
      originalPrice: _intValue(
        map['basePrice'] ?? map['originalPrice'],
        fallback: 22500,
      ),
      lifecyclePhase: _enumValue(
        GroupLifecyclePhase.values,
        map['lifecyclePhase'],
      ),
      messages: _parseMessages(map['messages']),
    );
  }

  Map<String, dynamic> toMap() {
    final members = <String, Map<String, dynamic>>{};
    for (final participant in participants) {
      if (participant.status != ParticipantStatus.active ||
          participant.quantity == 0) {
        continue;
      }
      members[participant.userId] = {
        'userName': participant.userName,
        'qty': participant.quantity,
        'joinedAt': Timestamp.fromDate(participant.joinedAt),
        if (participant.avatar != null) 'avatar': participant.avatar,
      };
    }

    return {
      'promotionId': promotionId,
      'name': name,
      'creatorId': creatorId,
      'creatorName': creatorName,
      'targetUnits': targetQuantity,
      'participantGoal': targetParticipants,
      'memberIds': members.keys.toList(growable: false),
      'members': members,
      'totalUnits': committedQuantity,
      'status': isCancelled
          ? 'cancelled'
          : deadline != null && !DateTime.now().isBefore(deadline!)
          ? 'expired'
          : committedQuantity >= targetQuantity
          ? 'targetReached'
          : 'forming',
      'cancelledBy': switch (cancelledBy) {
        GroupCancellationSource.creator => 'creator',
        GroupCancellationSource.seller => 'seller',
        null => null,
      },
      'deadline': deadline == null ? null : Timestamp.fromDate(deadline!),
      'location': location,
      'deliveryAvailable': deliveryAvailable,
      'isBuyerRequest': isBuyerRequest,
      'unitPrice': unitPrice,
      'basePrice': originalPrice,
      'lifecyclePhase': lifecyclePhase?.name,
    };
  }

  bool get isCancelled => cancelledBy != null;

  int get committedQuantity => participants
      .where((participant) => participant.status == ParticipantStatus.active)
      .fold(0, (total, participant) => total + participant.quantity);

  List<GroupParticipant> get activeParticipants => participants
      .where((participant) => participant.status == ParticipantStatus.active)
      .toList(growable: false);

  int get activeParticipantCount => activeParticipants.length;

  /// F6 + F7: progress and cost sharing for a seller promotion rule.
  /// Members are ordered by join time, so rounding ties go to the
  /// earliest member.
  PromotionResult promotionResult(
    PromotionRule rule, {
    required int unitPrice,
    bool promotionEnded = false,
    String? previewUserId,
    int? previewQuantity,
  }) {
    final members = [...activeParticipants]
      ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return PromotionCalculator.calculate(
      rule: rule,
      promotionEnded: promotionEnded,
      orders: [
        for (final member in members)
          MemberOrder(
            userId: member.userId,
            name: member.userName,
            // Preview: "what if this member had a different quantity?"
            units: member.userId == previewUserId && previewQuantity != null
                ? previewQuantity
                : member.quantity,
            unitPrice: unitPrice,
          ),
      ],
    );
  }

  bool get isCapacityFull => activeParticipantCount >= targetParticipants;

  GroupParticipant? participantFor(String userId) {
    for (final participant in participants) {
      if (participant.userId == userId &&
          participant.status == ParticipantStatus.active) {
        return participant;
      }
    }
    return null;
  }

  BuyingGroupStatus statusAt(DateTime now) {
    if (isCancelled) return BuyingGroupStatus.cancelled;
    final deadlineAt = deadline;
    if (deadlineAt != null && !now.isBefore(deadlineAt)) {
      return BuyingGroupStatus.expired;
    }
    if (committedQuantity >= targetQuantity) {
      return BuyingGroupStatus.targetReached;
    }
    return BuyingGroupStatus.open;
  }

  GroupLifecyclePhase currentPhase(DateTime now) {
    final s = statusAt(now);
    if (s == BuyingGroupStatus.cancelled) return GroupLifecyclePhase.cancelled;
    if (s == BuyingGroupStatus.expired) return GroupLifecyclePhase.expired;
    if (lifecyclePhase != null) return lifecyclePhase!;
    switch (s) {
      case BuyingGroupStatus.targetReached:
        return GroupLifecyclePhase.targetReached;
      case BuyingGroupStatus.open:
        return GroupLifecyclePhase.forming;
      case BuyingGroupStatus.cancelled:
        return GroupLifecyclePhase.cancelled;
      case BuyingGroupStatus.expired:
        return GroupLifecyclePhase.expired;
    }
  }

  bool canBeCancelledAt(DateTime now) {
    switch (currentPhase(now)) {
      case GroupLifecyclePhase.forming:
      case GroupLifecyclePhase.targetReached:
      case GroupLifecyclePhase.awaitingSeller:
        return true;
      case GroupLifecyclePhase.sellerConfirmed:
      case GroupLifecyclePhase.sellerRejected:
      case GroupLifecyclePhase.orderConfirmed:
      case GroupLifecyclePhase.preparing:
      case GroupLifecyclePhase.delivered:
      case GroupLifecyclePhase.completed:
      case GroupLifecyclePhase.cancelled:
      case GroupLifecyclePhase.expired:
        return false;
    }
  }

  BuyingGroup copyWith({
    List<GroupParticipant>? participants,
    GroupCancellationSource? cancelledBy,
    int? targetParticipants,
    String? creatorName,
    String? location,
    bool? deliveryAvailable,
    bool? isBuyerRequest,
    int? unitPrice,
    int? originalPrice,
    GroupLifecyclePhase? lifecyclePhase,
    List<GroupChatMessage>? messages,
  }) => BuyingGroup(
    id: id,
    promotionId: promotionId,
    name: name,
    creatorId: creatorId,
    targetQuantity: targetQuantity,
    deadline: deadline,
    participants: participants ?? this.participants,
    cancelledBy: cancelledBy ?? this.cancelledBy,
    targetParticipants: targetParticipants ?? this.targetParticipants,
    creatorName: creatorName ?? this.creatorName,
    location: location ?? this.location,
    deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
    isBuyerRequest: isBuyerRequest ?? this.isBuyerRequest,
    unitPrice: unitPrice ?? this.unitPrice,
    originalPrice: originalPrice ?? this.originalPrice,
    lifecyclePhase: lifecyclePhase ?? this.lifecyclePhase,
    messages: messages ?? this.messages,
  );

  static List<GroupChatMessage> _parseMessages(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((raw) {
          final map = Map<String, dynamic>.from(raw);
          return GroupChatMessage(
            id: _stringValue(map['id']),
            senderId: _stringValue(map['senderId']),
            senderName: _stringValue(map['senderName'], fallback: 'Member'),
            text: _stringValue(map['text']),
            timestamp: _dateValue(map['timestamp']) ?? DateTime.now(),
            isSystem: map['isSystem'] == true,
          );
        })
        .toList(growable: false);
  }
}

String _stringValue(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String? _nullableString(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _intValue(dynamic value, {int fallback = 0}) {
  if (value is num && value.isFinite) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

DateTime? _dateValue(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

T? _enumValue<T extends Enum>(List<T> values, dynamic value) {
  for (final candidate in values) {
    if (candidate.name == value) return candidate;
  }
  return null;
}
