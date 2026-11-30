import 'package:equatable/equatable.dart';

import '../../features/buying_groups/models/buying_group.dart';

class BuyingGroupState extends Equatable {
  const BuyingGroupState({
    this.groups = const [],
    this.isLoading = true,
    this.loadError,
  });

  final List<BuyingGroup> groups;
  final bool isLoading;
  final String? loadError;

  BuyingGroupState copyWith({
    List<BuyingGroup>? groups,
    bool? isLoading,
    String? loadError,
    bool clearLoadError = false,
  }) {
    return BuyingGroupState(
      groups: groups ?? this.groups,
      isLoading: isLoading ?? this.isLoading,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
    );
  }

  @override
  List<Object?> get props => [groups, isLoading, loadError];
}
