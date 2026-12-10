import 'package:flutter/foundation.dart';

import 'package:codeal/features/promotions/data/models/seller_promotion.dart';

abstract class SellerPromotionRepository extends ChangeNotifier {
  bool get isLoading;

  String? get loadError;

  List<SellerPromotion> get activePromotions;

  List<SellerPromotion> get allPromotions;

  SellerBusinessProfile get businessProfile;

  List<SellerPromotion> promotionsForSeller(String sellerId);

  SellerPromotion? findById(String promotionId);

  Future<SellerPromotion> publishPromotion({
    required String sellerId,
    required String sellerName,
    required String productName,
    required String description,
    required String condition,
    required String category,
    required int totalStock,
    required String image,
    required List<PriceTier> tiers,
    required int minGroupTarget,
    required int maxGroupTarget,
    required bool allowBuyerCreatedGroups,
    required bool deliveryAvailable,
    required String location,
    DateTime? deadline,
    bool asDraft = false,
  });

  Future<SellerPromotion> updatePromotion(SellerPromotion promotion);

  Future<SellerPromotion> updateStock({
    required String promotionId,
    required int newTotalStock,
    int committedUnits = 0,
  });

  Future<void> updateBusinessProfile(SellerBusinessProfile profile);

  Future<void> submitVerification({
    required String businessName,
    required String businessType,
    required String registrationNumber,
    required String taxId,
    required String address,
    required String email,
    required String phone,
  });

  Future<void> markDocumentUploaded(String docKey);
}
