import 'package:codeal/features/promotions/data/models/promotion_model.dart';

abstract class AbstractPromotionRepo {
  // ==========================================
  // GENERAL / BUYER OPERATIONS
  // ==========================================

  Future<List<PromotionModel>> getPromotions();

  Future<PromotionModel> getPromotionById(String id);

  Stream<List<PromotionModel>> watchPromotions();

  Stream<PromotionModel> watchPromotionById(String id);

  Future<List<PromotionModel>> getAvailablePromotions();

  Future<List<PromotionModel>> getFeaturedPromotions();

  Future<List<PromotionModel>> getPromotionsByCategory(String category);

  // ==========================================
  // SELLER OPERATIONS
  // ==========================================

  // Retrieve promotions belonging to one seller.
  Future<List<PromotionModel>> getSellerPromotions(String sellerId);

  // Listen to one seller's promotions in real time.
  Stream<List<PromotionModel>> watchSellerPromotions(String sellerId);

  // Create a promotion.
  Future<String> createPromotion(PromotionModel promotion);

  // Update an existing promotion.
  Future<void> updatePromotion(PromotionModel promotion);

  // Pause or reactivate a promotion.
  Future<void> setPromotionActive(
    String promotionId,
    String sellerId,
    bool isActive,
  );

  // Delete a promotion.
  Future<void> deletePromotion(String promotionId, String sellerId);
}
