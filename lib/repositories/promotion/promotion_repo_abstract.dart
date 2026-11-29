import '../../models/promotion_model.dart';

abstract class AbstractPromotionRepo {
  // Retrieve all promotions.
  Future<List<PromotionModel>> getPromotions();

  // Retrieve one promotion using its document ID.
  Future<PromotionModel> getPromotionById(String id);

  // Listen to real-time promotion updates.
  Stream<List<PromotionModel>> watchPromotions();

  // Listen to updates of a specific promotion.
  Stream<PromotionModel> watchPromotionById(String id);

  // Retrieve available promotions.
  Future<List<PromotionModel>> getAvailablePromotions();

  // Retrieve featured promotions.
  Future<List<PromotionModel>> getFeaturedPromotions();

  // Retrieve promotions by category.
  Future<List<PromotionModel>> getPromotionsByCategory(String category);
}
