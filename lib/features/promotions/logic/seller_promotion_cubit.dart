import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repository.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repo_abstract.dart';
import 'package:codeal/features/promotions/logic/seller_promotion_state.dart';

class SellerPromotionCubit extends Cubit<SellerPromotionState> {
  final AbstractPromotionRepo _repository;
  final String sellerId;

  StreamSubscription<List<PromotionModel>>? _subscription;

  SellerPromotionCubit({
    required this.sellerId,
    AbstractPromotionRepo? repository,
  }) : _repository = repository ?? PromotionRepository.getInstance(),
       super(const SellerPromotionState());

  // ==========================================
  // LOAD SELLER PROMOTIONS
  // ==========================================

  Future<void> loadPromotions() async {
    if (sellerId.trim().isEmpty) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Invalid seller account.',
          clearSuccess: true,
        ),
      );
      return;
    }

    await _subscription?.cancel();

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      _subscription = _repository
          .watchSellerPromotions(sellerId)
          .listen(
            (promotions) {
              if (isClosed) return;

              emit(
                state.copyWith(
                  promotions: promotions,
                  isLoading: false,
                  clearError: true,
                ),
              );
            },
            onError: (Object error) {
              if (isClosed) return;

              emit(
                state.copyWith(
                  isLoading: false,
                  errorMessage: _errorMessage(error),
                ),
              );
            },
          );
    } catch (error) {
      emit(
        state.copyWith(isLoading: false, errorMessage: _errorMessage(error)),
      );
    }
  }

  // ==========================================
  // CREATE PROMOTION
  // ==========================================

  Future<String?> createPromotion(PromotionModel promotion) async {
    if (promotion.sellerId != sellerId) {
      emit(
        state.copyWith(
          errorMessage: 'Invalid promotion ownership.',
          clearSuccess: true,
        ),
      );
      return null;
    }

    emit(
      state.copyWith(
        isActionLoading: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final id = await _repository.createPromotion(promotion);

      emit(
        state.copyWith(
          isActionLoading: false,
          successMessage: 'Promotion published successfully.',
        ),
      );

      return id;
    } catch (error) {
      emit(
        state.copyWith(
          isActionLoading: false,
          errorMessage: _errorMessage(error),
        ),
      );

      return null;
    }
  }

  // ==========================================
  // UPDATE PROMOTION
  // ==========================================

  Future<bool> updatePromotion(PromotionModel promotion) async {
    if (promotion.sellerId != sellerId) {
      emit(
        state.copyWith(
          errorMessage: 'Invalid promotion ownership.',
          clearSuccess: true,
        ),
      );
      return false;
    }

    emit(
      state.copyWith(
        isActionLoading: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await _repository.updatePromotion(promotion);

      emit(
        state.copyWith(
          isActionLoading: false,
          successMessage: 'Promotion updated successfully.',
        ),
      );

      return true;
    } catch (error) {
      emit(
        state.copyWith(
          isActionLoading: false,
          errorMessage: _errorMessage(error),
        ),
      );

      return false;
    }
  }

  // ==========================================
  // PAUSE / REACTIVATE PROMOTION
  // ==========================================

  Future<bool> setPromotionActive(String promotionId, bool isActive) async {
    emit(
      state.copyWith(
        isActionLoading: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await _repository.setPromotionActive(promotionId, sellerId, isActive);

      emit(
        state.copyWith(
          isActionLoading: false,
          successMessage: isActive
              ? 'Promotion reactivated successfully.'
              : 'Promotion paused successfully.',
        ),
      );

      return true;
    } catch (error) {
      emit(
        state.copyWith(
          isActionLoading: false,
          errorMessage: _errorMessage(error),
        ),
      );

      return false;
    }
  }

  // ==========================================
  // DELETE PROMOTION
  // ==========================================

  Future<bool> deletePromotion(String promotionId) async {
    emit(
      state.copyWith(
        isActionLoading: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await _repository.deletePromotion(promotionId, sellerId);

      emit(
        state.copyWith(
          isActionLoading: false,
          successMessage: 'Promotion deleted successfully.',
        ),
      );

      return true;
    } catch (error) {
      emit(
        state.copyWith(
          isActionLoading: false,
          errorMessage: _errorMessage(error),
        ),
      );

      return false;
    }
  }

  // ==========================================
  // HELPERS
  // ==========================================

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
