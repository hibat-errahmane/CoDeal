import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';

class DummySellerPromotionRepository extends SellerPromotionRepository {
  DummySellerPromotionRepository()
    : _promotions = [
        const SellerPromotion(
          id: 'promo_soundcore_q45',
          sellerId: 'seller_verdant_market',
          productName: 'Soundcore Q45 Headphones',
          sellerName: 'Verdant Market',
          availableStock: 24,
          totalStock: 34,
          quantityThresholds: [5, 8, 10],
          minGroupTarget: 5,
          maxGroupTarget: 12,
          image: 'assets/images/headphones.png',
          basePrice: 22500,
          lowestPrice: 15000,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Electronics',
          description: 'Tune into rich, detailed sound with adaptive noise cancellation, all-day comfort and up to 50 hours of wireless listening.',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 22500, savings: 0),
            PriceTier(minQuantity: 5, unitPrice: 19500, savings: 3000),
            PriceTier(minQuantity: 8, unitPrice: 17250, savings: 5250),
            PriceTier(minQuantity: 10, unitPrice: 15000, savings: 7500),
          ],
        ),
        const SellerPromotion(
          id: 'promo_barista_espresso',
          sellerId: 'seller_verdant_market',
          productName: 'Barista Mini Espresso Machine',
          sellerName: 'Verdant Market',
          availableStock: 14,
          totalStock: 24,
          quantityThresholds: [6, 10],
          minGroupTarget: 6,
          maxGroupTarget: 15,
          image: 'assets/images/coffee.png',
          basePrice: 29850,
          lowestPrice: 22350,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Home',
          description: 'Compact 15-bar espresso machine with microfoam milk frother for café-grade morning brews at home.',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 29850, savings: 0),
            PriceTier(minQuantity: 10, unitPrice: 22350, savings: 7500),
          ],
        ),
        const SellerPromotion(
          id: 'promo_halo_lamp',
          sellerId: 'seller_verdant_market',
          productName: 'Halo Desk Lamp',
          sellerName: 'Verdant Market',
          availableStock: 16,
          totalStock: 20,
          quantityThresholds: [4, 8, 12],
          minGroupTarget: 4,
          maxGroupTarget: 12,
          image: 'assets/images/bag.png',
          basePrice: 8850,
          lowestPrice: 5850,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Home',
          description: 'Warm glare-free LED desk lamp with touch dimming and adjustable aluminum arm for study or studio setups.',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 8850, savings: 0),
            PriceTier(minQuantity: 8, unitPrice: 5850, savings: 3000),
          ],
        ),
        const SellerPromotion(
          id: 'promo_canvas_tote',
          sellerId: 'seller_thread_and_co',
          productName: 'Everyday Canvas Tote',
          sellerName: 'Thread & Co.',
          availableStock: 18,
          quantityThresholds: [4, 8, 12],
          image: 'assets/images/tote.png',
          basePrice: 6000,
          lowestPrice: 3600,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Fashion',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 6000, savings: 0),
            PriceTier(minQuantity: 4, unitPrice: 4800, savings: 1200),
            PriceTier(minQuantity: 6, unitPrice: 4200, savings: 1800),
            PriceTier(minQuantity: 10, unitPrice: 3600, savings: 2400),
          ],
        ),
        const SellerPromotion(
          id: 'promo_glow_serum',
          sellerId: 'seller_kindred_skin',
          productName: 'Daily Glow Serum',
          sellerName: 'Kindred Skin',
          availableStock: 12,
          quantityThresholds: [3, 6, 10],
          image: 'assets/images/serum.png',
          basePrice: 4500,
          lowestPrice: 3000,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Beauty',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 4500, savings: 0),
            PriceTier(minQuantity: 3, unitPrice: 3600, savings: 900),
            PriceTier(minQuantity: 6, unitPrice: 3000, savings: 1500),
          ],
        ),
        const SellerPromotion(
          id: 'promo_thermal_bottle',
          sellerId: 'seller_atlas_outdoors',
          productName: 'Insulated Trail Bottle',
          sellerName: 'Atlas Outdoors',
          availableStock: 30,
          quantityThresholds: [4, 8, 12, 20],
          image: 'assets/images/bottle.png',
          basePrice: 3200,
          lowestPrice: 2200,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Outdoor',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 3200, savings: 0),
            PriceTier(minQuantity: 4, unitPrice: 2800, savings: 400),
            PriceTier(minQuantity: 8, unitPrice: 2500, savings: 700),
            PriceTier(minQuantity: 12, unitPrice: 2200, savings: 1000),
          ],
        ),
        const SellerPromotion(
          id: 'promo_local_honey',
          sellerId: 'seller_ruche_du_tell',
          productName: 'Mountain Wildflower Honey',
          sellerName: 'Ruche du Tell',
          availableStock: 32,
          quantityThresholds: [6, 12, 18, 24],
          image: 'assets/images/coffee.png',
          basePrice: 2800,
          lowestPrice: 1900,
          location: 'Tipaza, Algeria',
          deliveryAvailable: true,
          category: 'Food',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 2800, savings: 0),
            PriceTier(minQuantity: 6, unitPrice: 2400, savings: 400),
            PriceTier(minQuantity: 12, unitPrice: 2100, savings: 700),
            PriceTier(minQuantity: 18, unitPrice: 1900, savings: 900),
          ],
        ),
        const SellerPromotion(
          id: 'promo_portable_speaker',
          sellerId: 'seller_north_star_audio',
          productName: 'Pocket Bluetooth Speaker',
          sellerName: 'North Star Audio',
          availableStock: 20,
          quantityThresholds: [4, 8, 12, 16],
          image: 'assets/images/headphones.png',
          basePrice: 8500,
          lowestPrice: 5850,
          location: 'Alger Centre, Alger',
          deliveryAvailable: true,
          category: 'Electronics',
          tiers: [
            PriceTier(minQuantity: 1, unitPrice: 8500, savings: 0),
            PriceTier(minQuantity: 4, unitPrice: 7200, savings: 1300),
            PriceTier(minQuantity: 8, unitPrice: 5850, savings: 2650),
          ],
        ),
      ];

  final List<SellerPromotion> _promotions;
  int _nextPromoId = 0;

  SellerBusinessProfile _businessProfile = const SellerBusinessProfile(
    sellerId: 'seller_verdant_market',
    ownerName: 'Youssef Amrani',
    storeName: 'Verdant Market',
    category: 'Electronics & home essentials',
    description: 'Everyday upgrades, thoughtfully chosen. Verdant Market brings reliable electronics and home essentials to your community at prices that get better together.',
    email: 'hello@verdant.example',
    phone: '+213 555 014 848',
    address: 'Alger Centre, Alger',
    wilaya: 'Alger',
    city: 'Alger Centre',
    website: 'verdant.example',
    verificationState: BusinessVerificationState.verified,
  );

  @override
  SellerBusinessProfile get businessProfile => _businessProfile;

  @override
  bool get isLoading => false;

  @override
  String? get loadError => null;

  @override
  List<SellerPromotion> get activePromotions =>
      List.unmodifiable(_promotions.where((promotion) => promotion.isLive));

  @override
  List<SellerPromotion> get allPromotions => List.unmodifiable(_promotions);

  @override
  List<SellerPromotion> promotionsForSeller(String sellerId) =>
      List.unmodifiable(
        _promotions.where((promotion) => promotion.sellerId == sellerId),
      );

  @override
  SellerPromotion? findById(String promotionId) {
    for (final promotion in _promotions) {
      if (promotion.id == promotionId && promotion.isLive) return promotion;
    }
    return null;
  }

  SellerPromotion? findAnyById(String promotionId) {
    for (final promotion in _promotions) {
      if (promotion.id == promotionId) return promotion;
    }
    return null;
  }

  @override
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
  }) async {
    final cleanName = productName.trim();
    if (cleanName.isEmpty) {
      throw const GroupActionException('Enter a product name.');
    }
    if (totalStock < 1) {
      throw const GroupActionException('Stock must be at least 1 unit.');
    }
    if (tiers.isEmpty) {
      throw const GroupActionException('Add at least one price tier.');
    }

    final sortedTiers = List<PriceTier>.from(tiers)
      ..sort((a, b) => a.minQuantity.compareTo(b.minQuantity));
    final basePrice = sortedTiers.first.unitPrice;
    final lowestPrice = sortedTiers.last.unitPrice;
    final normalizedTiers = sortedTiers
        .map(
          (t) => t.copyWith(
            savings: (basePrice - t.unitPrice).clamp(0, basePrice),
          ),
        )
        .toList(growable: false);

    final thresholds = normalizedTiers
        .where((t) => t.minQuantity > 1)
        .map((t) => t.minQuantity)
        .toList();
    if (thresholds.isEmpty) {
      thresholds.add(minGroupTarget);
    }

    final promotion = SellerPromotion(
      id: 'promo_${DateTime.now().microsecondsSinceEpoch}_${_nextPromoId++}',
      sellerId: sellerId,
      productName: cleanName,
      sellerName: sellerName,
      availableStock: totalStock,
      totalStock: totalStock,
      quantityThresholds: thresholds,
      isActive: !asDraft,
      status: asDraft ? PromotionStatus.draft : PromotionStatus.active,
      condition: condition,
      minGroupTarget: minGroupTarget,
      maxGroupTarget: maxGroupTarget,
      allowBuyerCreatedGroups: allowBuyerCreatedGroups,
      deadline: deadline,
      image: image,
      basePrice: basePrice,
      lowestPrice: lowestPrice,
      location: location,
      deliveryAvailable: deliveryAvailable,
      isVerifiedSeller:
          _businessProfile.verificationState ==
          BusinessVerificationState.verified,
      category: category,
      description: description.trim().isEmpty
          ? 'Group-buy offer by $sellerName.'
          : description.trim(),
      tiers: normalizedTiers,
    );

    _promotions.insert(0, promotion);
    notifyListeners();
    return promotion;
  }

  @override
  Future<SellerPromotion> updatePromotion(SellerPromotion promotion) async {
    final index = _promotions.indexWhere((p) => p.id == promotion.id);
    if (index == -1) {
      throw const GroupActionException('Promotion not found.');
    }
    _promotions[index] = promotion;
    notifyListeners();
    return promotion;
  }

  @override
  Future<SellerPromotion> updateStock({
    required String promotionId,
    required int newTotalStock,
    int committedUnits = 0,
  }) async {
    final index = _promotions.indexWhere((p) => p.id == promotionId);
    if (index == -1) {
      throw const GroupActionException('Promotion not found.');
    }
    if (newTotalStock < committedUnits) {
      throw GroupActionException(
        'Stock cannot be reduced below $committedUnits committed units.',
      );
    }
    final current = _promotions[index];
    final available = (newTotalStock - committedUnits).clamp(0, newTotalStock);
    final updated = current.copyWith(
      totalStock: newTotalStock,
      availableStock: available,
    );
    _promotions[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<void> updateBusinessProfile(SellerBusinessProfile profile) async {
    _businessProfile = profile;
    notifyListeners();
  }

  @override
  Future<void> submitVerification({
    required String businessName,
    required String businessType,
    required String registrationNumber,
    required String taxId,
    required String address,
    required String email,
    required String phone,
  }) async {
    _businessProfile = _businessProfile.copyWith(
      storeName: businessName,
      businessType: businessType,
      registrationNumber: registrationNumber,
      taxId: taxId,
      address: address,
      email: email,
      phone: phone,
      verificationState: BusinessVerificationState.inReview,
    );
    notifyListeners();
  }

  @override
  Future<void> markDocumentUploaded(String docKey) async {
    switch (docKey) {
      case 'registration':
        _businessProfile = _businessProfile.copyWith(
          registrationDocUploaded: true,
        );
        break;
      case 'identity':
        _businessProfile = _businessProfile.copyWith(identityDocUploaded: true);
        break;
      case 'address':
        _businessProfile = _businessProfile.copyWith(addressDocUploaded: true);
        break;
    }
    notifyListeners();
  }
}
