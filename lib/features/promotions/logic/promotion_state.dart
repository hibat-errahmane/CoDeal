import 'package:equatable/equatable.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';

enum PromotionSort {
  recommended,
  newest,
  priceLowToHigh,
  priceHighToLow,
  highestSavings,
}

abstract class PromotionState extends Equatable {
  const PromotionState();

  @override
  List<Object?> get props => [];
}

class PromotionInitial extends PromotionState {
  const PromotionInitial();
}

class PromotionLoading extends PromotionState {
  const PromotionLoading();
}

class PromotionLoaded extends PromotionState {
  final List<PromotionModel> allPromotions;
  final List<PromotionModel> availablePromotions;
  final List<PromotionModel> filteredPromotions;
  final List<PromotionModel> featuredPromotions;
  final List<PromotionModel> popularPromotions;

  final String searchQuery;
  final String? selectedCategory;
  final String? selectedCity;
  final String? selectedWilaya;
  final String? selectedCondition;

  final double? minPrice;
  final double? maxPrice;

  final PromotionSort sortBy;

  const PromotionLoaded({
    required this.allPromotions,
    required this.availablePromotions,
    required this.filteredPromotions,
    required this.featuredPromotions,
    required this.popularPromotions,
    this.searchQuery = '',
    this.selectedCategory,
    this.selectedCity,
    this.selectedWilaya,
    this.selectedCondition,
    this.minPrice,
    this.maxPrice,
    this.sortBy = PromotionSort.recommended,
  });

  bool get hasActiveFilters =>
      selectedCategory != null ||
      selectedCity != null ||
      selectedWilaya != null ||
      selectedCondition != null ||
      minPrice != null ||
      maxPrice != null;

  int get activeFilterCount {
    return [
      selectedCategory,
      selectedCity,
      selectedWilaya,
      selectedCondition,
      minPrice,
      maxPrice,
    ].where((value) => value != null).length;
  }

  bool get hasSearchQuery => searchQuery.trim().isNotEmpty;

  bool get hasResults => filteredPromotions.isNotEmpty;

  int get resultCount => filteredPromotions.length;

  @override
  List<Object?> get props => [
    allPromotions,
    availablePromotions,
    filteredPromotions,
    featuredPromotions,
    popularPromotions,
    searchQuery,
    selectedCategory,
    selectedCity,
    selectedWilaya,
    selectedCondition,
    minPrice,
    maxPrice,
    sortBy,
  ];
}

class PromotionError extends PromotionState {
  final String message;

  const PromotionError(this.message);

  @override
  List<Object?> get props => [message];
}
