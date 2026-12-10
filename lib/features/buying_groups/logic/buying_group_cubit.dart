import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/buying_groups/logic/buying_group_state.dart';

class BuyingGroupCubit extends Cubit<BuyingGroupState> {
  BuyingGroupCubit({required this.repository})
    : super(const BuyingGroupState()) {
    repository.addListener(_syncRepositoryState);
    _syncRepositoryState();
  }

  final BuyingGroupRepository repository;

  List<BuyingGroup> get groups => state.groups;

  bool get isLoading => state.isLoading;

  String? get loadError => state.loadError;

  GroupActor get currentActor => repository.currentActor;

  DateTime get currentTime => repository.currentTime;

  BuyingGroup? findById(String groupId) {
    for (final group in state.groups) {
      if (group.id == groupId) return group;
    }
    return null;
  }

  int maxJoinQuantity(String groupId) => repository.maxJoinQuantity(groupId);

  Future<BuyingGroup> createGroup({
    required String promotionId,
    required String name,
    required int targetQuantity,
    required int initialQuantity,
    required DateTime? deadline,
    int targetParticipants = 6,
    String? location,
    bool? deliveryAvailable,
  }) {
    return repository.createGroup(
      promotionId: promotionId,
      name: name,
      targetQuantity: targetQuantity,
      initialQuantity: initialQuantity,
      deadline: deadline,
      targetParticipants: targetParticipants,
      location: location,
      deliveryAvailable: deliveryAvailable,
    );
  }

  Future<BuyingGroup> cancelGroup({required String groupId}) {
    return repository.cancelGroup(groupId: groupId);
  }

  Future<BuyingGroup> approveGroup({required String groupId}) {
    return repository.approveGroup(groupId: groupId);
  }

  Future<BuyingGroup> rejectGroup({
    required String groupId,
    String reason = 'supplier shortage',
  }) {
    return repository.rejectGroup(groupId: groupId, reason: reason);
  }

  Future<BuyingGroup> advanceOrderPhase({
    required String groupId,
    required GroupLifecyclePhase nextPhase,
  }) {
    return repository.advanceOrderPhase(groupId: groupId, nextPhase: nextPhase);
  }

  Future<BuyingGroup> joinGroup({
    required String groupId,
    required int quantity,
    String? deliveryWilaya,
    String? deliveryCity,
  }) {
    return repository.joinGroup(
      groupId: groupId,
      quantity: quantity,
      deliveryWilaya: deliveryWilaya,
      deliveryCity: deliveryCity,
    );
  }

  Future<BuyingGroup> leaveGroup({
    required String groupId,
    required int quantity,
  }) {
    return repository.leaveGroup(groupId: groupId, quantity: quantity);
  }

  Future<void> sendChatMessage({
    required String groupId,
    required String text,
  }) {
    return repository.sendChatMessage(groupId: groupId, text: text);
  }

  void _syncRepositoryState() {
    if (isClosed) return;

    final error = repository.loadError;
    emit(
      state.copyWith(
        groups: repository.groups,
        isLoading: repository.isLoading,
        loadError: error,
        clearLoadError: error == null,
      ),
    );
  }

  @override
  Future<void> close() {
    repository.removeListener(_syncRepositoryState);
    return super.close();
  }
}
