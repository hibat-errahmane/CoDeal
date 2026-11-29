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

  bool get isCancelled => cancelledBy != null;

  int get committedQuantity => participants
      .where((participant) => participant.status == ParticipantStatus.active)
      .fold(0, (total, participant) => total + participant.quantity);

  List<GroupParticipant> get activeParticipants => participants
      .where((participant) => participant.status == ParticipantStatus.active)
      .toList(growable: false);

  int get activeParticipantCount => activeParticipants.length;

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
}
