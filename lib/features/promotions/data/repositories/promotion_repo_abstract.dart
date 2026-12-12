import 'package:codeal/features/promotions/data/models/promotion_model.dart';

abstract class AbstractPromotionRepo {
  Future<List<PromotionModel>> getPromotions();

  Future<PromotionModel> getPromotionById(String id);

  Stream<List<PromotionModel>> watchPromotions();

  Stream<PromotionModel> watchPromotionById(String id);

  Future<List<PromotionModel>> getAvailablePromotions();

  Future<List<PromotionModel>> getFeaturedPromotions();

  Future<List<PromotionModel>> getPromotionsByCategory(String category);

  Future<List<PromotionModel>> getSellerPromotions(String sellerId);

  Stream<List<PromotionModel>> watchSellerPromotions(String sellerId);

  Future<String> createPromotion(PromotionModel promotion);

  Future<void> updatePromotion(PromotionModel promotion);

  Future<void> setPromotionActive(
    String promotionId,
    String sellerId,
    bool isActive,
  );

  Future<void> deletePromotion(String promotionId, String sellerId);
}
