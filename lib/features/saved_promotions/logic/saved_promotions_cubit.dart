import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/core/models/return_result.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/saved_promotions/data/saved_promotion_repository.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_state.dart';

class SavedPromotionsCubit extends Cubit<SavedPromotionsState> {
  final SavedPromotionRepository repository;

  SavedPromotionsCubit(this.repository) : super(SavedPromotionsInitial());

  // Retrieve saved promotions
  Future<void> loadSavedPromotions(String userId) async {
    emit(SavedPromotionsLoading());

    try {
      final promotions = await repository.getSavedPromotions(userId);

      emit(SavedPromotionsLoaded(promotions));
    } catch (e) {
      emit(SavedPromotionsError(e.toString()));
    }
  }

  // Save a promotion
  Future<void> savePromotion(PromotionModel promotion, String userId) async {
    try {
      await repository.savePromotion(promotion, userId);

      await loadSavedPromotions(userId);
    } catch (e) {
      emit(SavedPromotionsError(e.toString()));
    }
  }

  // Remove a promotion
  Future<ReturnResult> removePromotion(
    String promotionId,
    String userId,
  ) async {
    try {
      await repository.removePromotion(promotionId, userId);

      await loadSavedPromotions(userId);

      return const ReturnResult.success('Removed from saved promotions.');
    } catch (e) {
      emit(SavedPromotionsError(e.toString()));
      return ReturnResult.failure('Could not remove promotion: $e');
    }
  }
}
