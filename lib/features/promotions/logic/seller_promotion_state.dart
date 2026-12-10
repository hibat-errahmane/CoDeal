import 'package:equatable/equatable.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';

class SellerPromotionState extends Equatable {
  final List<PromotionModel> promotions;
  final bool isLoading;
  final bool isActionLoading;
  final String? errorMessage;
  final String? successMessage;

  const SellerPromotionState({
    this.promotions = const [],
    this.isLoading = false,
    this.isActionLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  int get totalPromotions => promotions.length;

  int get activePromotions => promotions.where((p) => p.isAvailable).length;

  int get pausedPromotions =>
      promotions.where((p) => !p.isActive && !p.isExpired).length;

  int get expiredPromotions => promotions.where((p) => p.isExpired).length;

  int get outOfStockPromotions =>
      promotions.where((p) => p.isOutOfStock).length;

  SellerPromotionState copyWith({
    List<PromotionModel>? promotions,
    bool? isLoading,
    bool? isActionLoading,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SellerPromotionState(
      promotions: promotions ?? this.promotions,
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    promotions,
    isLoading,
    isActionLoading,
    errorMessage,
    successMessage,
  ];
}
