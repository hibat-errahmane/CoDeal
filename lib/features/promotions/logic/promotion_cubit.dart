import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repo_abstract.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repository.dart';

import 'package:codeal/features/promotions/logic/promotion_state.dart';

class PromotionCubit extends Cubit<PromotionState> {
  final AbstractPromotionRepo repo;

  PromotionCubit({AbstractPromotionRepo? repository})
    : repo = repository ?? PromotionRepository.getInstance(),
      super(const PromotionInitial());

  // Real-time Firestore subscription.
  StreamSubscription<List<PromotionModel>>? _subscription;

  // Periodically refresh promotion expiration status.
  Timer? _expirationTimer;

  int _loadGeneration = 0;

  // Store all retrieved promotions.
  List<PromotionModel> _allPromotions = [];

  bool _hasLoaded = false;

  // Search and filter values.
  String _searchQuery = '';

  String? _selectedCategory;
  String? _selectedCity;
  String? _selectedWilaya;
  String? _selectedCondition;

  double? _minPrice;
  double? _maxPrice;

  PromotionSort _sortBy = PromotionSort.recommended;

  // ==========================================
  // LOAD PROMOTIONS
  // ==========================================

  Future<void> loadPromotions() async {
    if (isClosed) return;

    final generation = ++_loadGeneration;

    _expirationTimer?.cancel();
    _hasLoaded = false;

    emit(const PromotionLoading());

    await _subscription?.cancel();

    if (isClosed || generation != _loadGeneration) {
      return;
    }

    try {
      _subscription = repo.watchPromotions().listen(
        (promotions) {
          if (isClosed || generation != _loadGeneration) {
            return;
          }

          _allPromotions = promotions;
          _hasLoaded = true;

          _emitLoaded();
        },
        onError: (Object error) {
          if (isClosed || generation != _loadGeneration) {
            return;
          }

          _hasLoaded = false;

          emit(PromotionError(_getErrorMessage(error)));
        },
      );

      // Deadlines can expire even when Firestore
      // documents have not changed.
      _expirationTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (!isClosed && _hasLoaded) {
          _emitLoaded();
        }
      });
    } catch (error) {
      if (isClosed || generation != _loadGeneration) {
        return;
      }

      emit(PromotionError(_getErrorMessage(error)));
    }
  }

  // Refresh the promotion collection.
  Future<void> refreshPromotions() async {
    await loadPromotions();
  }

  // ==========================================
  // SEARCH
  // ==========================================

  void searchPromotions(String query) {
    _searchQuery = query.trim();

    _emitLoaded();
  }

  void clearSearch() {
    _searchQuery = '';

    _emitLoaded();
  }

  // ==========================================
  // CATEGORY FILTER
  // ==========================================

  void selectCategory(String? category) {
    final value = _optionalValue(category);

    _selectedCategory = value?.toLowerCase() == 'all' ? null : value;

    _emitLoaded();
  }

  // ==========================================
  // LOCATION FILTERS
  // ==========================================

  void selectWilaya(String? wilaya) {
    final value = _optionalValue(wilaya);

    if (_selectedWilaya != value) {
      // Clear the previous city when changing wilaya.
      _selectedCity = null;
    }

    _selectedWilaya = value;

    _emitLoaded();
  }

  void selectCity(String? city) {
    _selectedCity = _optionalValue(city);

    _emitLoaded();
  }

  void selectLocation({String? wilaya, String? city}) {
    _selectedWilaya = _optionalValue(wilaya);
    _selectedCity = _optionalValue(city);

    _emitLoaded();
  }

  // ==========================================
  // CONDITION FILTER
  // ==========================================

  void selectCondition(String? condition) {
    final value = _optionalValue(condition);

    _selectedCondition = value?.toLowerCase() == 'all' ? null : value;

    _emitLoaded();
  }

  // ==========================================
  // PRICE FILTER
  // ==========================================

  bool setPriceRange({double? minPrice, double? maxPrice}) {
    if (!_isValidPriceRange(minPrice, maxPrice)) {
      return false;
    }

    _minPrice = minPrice;
    _maxPrice = maxPrice;

    _emitLoaded();

    return true;
  }

  void clearPriceRange() {
    _minPrice = null;
    _maxPrice = null;

    _emitLoaded();
  }

  // ==========================================
  // SORTING
  // ==========================================

  void setSort(PromotionSort sortBy) {
    _sortBy = sortBy;

    _emitLoaded();
  }

  // ==========================================
  // APPLY MULTIPLE FILTERS
  // ==========================================

  bool applyFilters({
    String? category,
    String? wilaya,
    String? city,
    String? condition,
    double? minPrice,
    double? maxPrice,
    PromotionSort sortBy = PromotionSort.recommended,
  }) {
    if (!_isValidPriceRange(minPrice, maxPrice)) {
      return false;
    }

    _selectedCategory = _optionalValue(category);
    _selectedWilaya = _optionalValue(wilaya);
    _selectedCity = _optionalValue(city);
    _selectedCondition = _optionalValue(condition);

    if (_selectedCategory?.toLowerCase() == 'all') {
      _selectedCategory = null;
    }

    if (_selectedCondition?.toLowerCase() == 'all') {
      _selectedCondition = null;
    }

    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _sortBy = sortBy;

    _emitLoaded();

    return true;
  }

  // ==========================================
  // RESET FILTERS
  // ==========================================

  void clearFilters() {
    _selectedCategory = null;
    _selectedCity = null;
    _selectedWilaya = null;
    _selectedCondition = null;

    _minPrice = null;
    _maxPrice = null;

    _sortBy = PromotionSort.recommended;

    _emitLoaded();
  }

  void resetSearchAndFilters() {
    _searchQuery = '';

    clearFilters();
  }

  // ==========================================
  // AVAILABLE PROMOTIONS
  // ==========================================

  List<PromotionModel> _getAvailablePromotions() {
    return _allPromotions.where((promotion) => promotion.isAvailable).toList();
  }

  // ==========================================
  // FEATURED PROMOTIONS
  // ==========================================

  List<PromotionModel> _getFeaturedPromotions(List<PromotionModel> promotions) {
    final featured = promotions
        .where((promotion) => promotion.isFeatured)
        .toList();

    // Prioritize promotions marked as featured.
    if (featured.isNotEmpty) {
      return featured;
    }

    // Fallback: promotions with highest savings.
    final sorted = [...promotions];

    sorted.sort(
      (a, b) =>
          b.maximumSavingsPercentage.compareTo(a.maximumSavingsPercentage),
    );

    return sorted.take(3).toList();
  }

  // ==========================================
  // POPULAR PROMOTIONS
  // ==========================================

  List<PromotionModel> _getPopularPromotions(List<PromotionModel> promotions) {
    final sorted = [...promotions];

    // Use reserved units as a temporary
    // popularity indicator for the MVP.
    sorted.sort((a, b) {
      final comparison = b.reservedUnits.compareTo(a.reservedUnits);

      if (comparison != 0) {
        return comparison;
      }

      return b.maximumSavingsPercentage.compareTo(a.maximumSavingsPercentage);
    });

    return sorted.take(10).toList();
  }

  // ==========================================
  // FILTERING LOGIC
  // ==========================================

  List<PromotionModel> _filterPromotions(List<PromotionModel> promotions) {
    final query = _normalize(_searchQuery);

    return promotions.where((promotion) {
      // Search across product information.
      if (query.isNotEmpty) {
        final searchableText = _normalize(
          '${promotion.title} '
          '${promotion.description} '
          '${promotion.category} '
          '${promotion.seller} '
          '${promotion.city} '
          '${promotion.wilaya ?? ''}',
        );

        final words = query.split(RegExp(r'\s+'));

        final matchesSearch = words.every(
          (word) => searchableText.contains(word),
        );

        if (!matchesSearch) {
          return false;
        }
      }

      // Category filter.
      if (_selectedCategory != null &&
          _normalize(promotion.category) != _normalize(_selectedCategory!)) {
        return false;
      }

      // Wilaya filter.
      if (_selectedWilaya != null &&
          _normalize(promotion.wilaya ?? '') != _normalize(_selectedWilaya!)) {
        return false;
      }

      // City filter.
      if (_selectedCity != null &&
          _normalize(promotion.city) != _normalize(_selectedCity!)) {
        return false;
      }

      // Condition filter.
      if (_selectedCondition != null &&
          _normalize(promotion.condition) != _normalize(_selectedCondition!)) {
        return false;
      }

      // Price filter based on the lowest
      // advertised group-buying price.
      final price = promotion.lowestPrice;

      if (_minPrice != null && price < _minPrice!) {
        return false;
      }

      if (_maxPrice != null && price > _maxPrice!) {
        return false;
      }

      return true;
    }).toList();
  }

  // ==========================================
  // SORTING LOGIC
  // ==========================================

  List<PromotionModel> _sortPromotions(List<PromotionModel> promotions) {
    final sorted = [...promotions];

    switch (_sortBy) {
      case PromotionSort.recommended:
        sorted.sort((a, b) {
          if (a.isFeatured != b.isFeatured) {
            return a.isFeatured ? -1 : 1;
          }

          return b.maximumSavingsPercentage.compareTo(
            a.maximumSavingsPercentage,
          );
        });
        break;

      case PromotionSort.newest:
        sorted.sort((a, b) {
          final first = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

          final second = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

          return second.compareTo(first);
        });
        break;

      case PromotionSort.priceLowToHigh:
        sorted.sort((a, b) => a.lowestPrice.compareTo(b.lowestPrice));
        break;

      case PromotionSort.priceHighToLow:
        sorted.sort((a, b) => b.lowestPrice.compareTo(a.lowestPrice));
        break;

      case PromotionSort.highestSavings:
        sorted.sort(
          (a, b) =>
              b.maximumSavingsPercentage.compareTo(a.maximumSavingsPercentage),
        );
        break;
    }

    return sorted;
  }

  // ==========================================
  // FILTER OPTIONS
  // ==========================================

  List<String> get categories {
    return _getAvailablePromotions()
        .map((promotion) => promotion.category)
        .where((value) => value.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get cities {
    return _getAvailablePromotions()
        .map((promotion) => promotion.city)
        .where((value) => value.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get wilayas {
    return _getAvailablePromotions()
        .map((promotion) => promotion.wilaya ?? '')
        .where((value) => value.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get conditions {
    return _getAvailablePromotions()
        .map((promotion) => promotion.condition)
        .where((value) => value.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  // ==========================================
  // EMIT UPDATED STATE
  // ==========================================

  void _emitLoaded() {
    if (isClosed || !_hasLoaded) return;

    final available = _getAvailablePromotions();

    final filtered = _filterPromotions(available);

    final sorted = _sortPromotions(filtered);

    final featured = _getFeaturedPromotions(available);

    final popular = _getPopularPromotions(available);

    emit(
      PromotionLoaded(
        allPromotions: List.unmodifiable(_allPromotions),
        availablePromotions: List.unmodifiable(available),
        filteredPromotions: List.unmodifiable(sorted),
        featuredPromotions: List.unmodifiable(featured),
        popularPromotions: List.unmodifiable(popular),
        searchQuery: _searchQuery,
        selectedCategory: _selectedCategory,
        selectedCity: _selectedCity,
        selectedWilaya: _selectedWilaya,
        selectedCondition: _selectedCondition,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        sortBy: _sortBy,
      ),
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================

  String _normalize(String value) {
    return value.trim().toLowerCase();
  }

  String? _optionalValue(String? value) {
    final normalized = value?.trim();

    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return normalized;
  }

  bool _isValidPriceRange(double? minPrice, double? maxPrice) {
    if (minPrice != null && (!minPrice.isFinite || minPrice < 0)) {
      return false;
    }

    if (maxPrice != null && (!maxPrice.isFinite || maxPrice < 0)) {
      return false;
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      return false;
    }

    return true;
  }

  // ==========================================
  // ERROR HANDLING
  // ==========================================

  String _getErrorMessage(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission '
              'to view promotions.';

        case 'unavailable':
          return 'Unable to connect. '
              'Check your internet connection.';

        case 'not-found':
          return 'Promotion not found.';

        default:
          return 'Unable to retrieve promotions.';
      }
    }

    if (error is FormatException) {
      return error.message;
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  // ==========================================
  // CLEANUP
  // ==========================================

  @override
  Future<void> close() async {
    _loadGeneration++;

    _expirationTimer?.cancel();

    await _subscription?.cancel();

    return super.close();
  }
}
