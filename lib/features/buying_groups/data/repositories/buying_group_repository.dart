import 'package:flutter/foundation.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';

class GroupActionException implements Exception {
  const GroupActionException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class BuyingGroupRepository extends ChangeNotifier {
  GroupActor get currentActor;

  DateTime get currentTime;

  List<BuyingGroup> get groups;

  bool get isLoading;

  String? get loadError;

  BuyingGroup? findById(String groupId);

  int maxJoinQuantity(String groupId);

  Future<BuyingGroup> createGroup({
    required String promotionId,
    required String name,
    required int targetQuantity,
    required int initialQuantity,
    required DateTime? deadline,
    int targetParticipants = 6,
    String? location,
    bool? deliveryAvailable,
  });

  Future<BuyingGroup> cancelGroup({required String groupId});

  Future<BuyingGroup> approveGroup({required String groupId});

  Future<BuyingGroup> rejectGroup({required String groupId, String reason});

  Future<BuyingGroup> advanceOrderPhase({
    required String groupId,
    required GroupLifecyclePhase nextPhase,
  });

  Future<BuyingGroup> joinGroup({
    required String groupId,
    required int quantity,
    String? deliveryWilaya,
    String? deliveryCity,
  });

  Future<BuyingGroup> leaveGroup({
    required String groupId,
    required int quantity,
  });

  Future<void> sendChatMessage({required String groupId, required String text});
}
