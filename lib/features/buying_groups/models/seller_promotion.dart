enum PromotionStatus { active, draft, ended }

enum BusinessVerificationState {
  verified,
  inReview,
  changesRequired,
  unverified,
}

class SellerBusinessProfile {
  const SellerBusinessProfile({
    required this.sellerId,
    required this.ownerName,
    required this.storeName,
    required this.category,
    required this.description,
    required this.email,
    required this.phone,
    required this.address,
    required this.wilaya,
    required this.city,
    required this.website,
    this.verificationState = BusinessVerificationState.verified,
    this.applicationId = 'VR-2048',
    this.registrationNumber = 'RC-16/00-2048912B22',
    this.taxId = 'NIF-002216002048912',
    this.businessType = 'Registered retailer',
    this.registrationDocUploaded = true,
    this.identityDocUploaded = true,
    this.addressDocUploaded = true,
  });

  final String sellerId;
  final String ownerName;
  final String storeName;
  final String category;
  final String description;
  final String email;
  final String phone;
  final String address;
  final String wilaya;
  final String city;
  final String website;
  final BusinessVerificationState verificationState;
  final String applicationId;
  final String registrationNumber;
  final String taxId;
  final String businessType;
  final bool registrationDocUploaded;
  final bool identityDocUploaded;
  final bool addressDocUploaded;

  SellerBusinessProfile copyWith({
    String? ownerName,
    String? storeName,
    String? category,
    String? description,
    String? email,
    String? phone,
    String? address,
    String? wilaya,
    String? city,
    String? website,
    BusinessVerificationState? verificationState,
    String? registrationNumber,
    String? taxId,
    String? businessType,
    bool? registrationDocUploaded,
    bool? identityDocUploaded,
    bool? addressDocUploaded,
  }) => SellerBusinessProfile(
    sellerId: sellerId,
    ownerName: ownerName ?? this.ownerName,
    storeName: storeName ?? this.storeName,
    category: category ?? this.category,
    description: description ?? this.description,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    wilaya: wilaya ?? this.wilaya,
    city: city ?? this.city,
    website: website ?? this.website,
    verificationState: verificationState ?? this.verificationState,
    applicationId: applicationId,
    registrationNumber: registrationNumber ?? this.registrationNumber,
    taxId: taxId ?? this.taxId,
    businessType: businessType ?? this.businessType,
    registrationDocUploaded:
        registrationDocUploaded ?? this.registrationDocUploaded,
    identityDocUploaded: identityDocUploaded ?? this.identityDocUploaded,
    addressDocUploaded: addressDocUploaded ?? this.addressDocUploaded,
  );
}

class PriceTier {
  const PriceTier({
    required this.minQuantity,
    required this.unitPrice,
    this.savings = 0,
  });

  final int minQuantity;
  final int unitPrice;
  final int savings;

  PriceTier copyWith({int? minQuantity, int? unitPrice, int? savings}) =>
      PriceTier(
        minQuantity: minQuantity ?? this.minQuantity,
        unitPrice: unitPrice ?? this.unitPrice,
        savings: savings ?? this.savings,
      );
}

class SellerPromotion {
  const SellerPromotion({
    required this.id,
    required this.sellerId,
    required this.productName,
    required this.sellerName,
    required this.availableStock,
    required this.quantityThresholds,
    this.isActive = true,
    this.status = PromotionStatus.active,
    this.condition = 'New',
    int? totalStock,
    this.minGroupTarget = 5,
    this.maxGroupTarget = 12,
    this.allowBuyerCreatedGroups = true,
    this.deadline,
    this.image = 'assets/images/headphones.png',
    this.basePrice = 22500,
    this.lowestPrice = 15000,
    this.location = 'Alger Centre, Alger',
    this.deliveryAvailable = true,
    this.isVerifiedSeller = true,
    this.category = 'Electronics',
    this.description =
        'Tune into rich, detailed sound with adaptive noise cancellation and all-day comfort.',
    this.tiers = const [
      PriceTier(minQuantity: 1, unitPrice: 22500, savings: 0),
      PriceTier(minQuantity: 5, unitPrice: 19500, savings: 3000),
      PriceTier(minQuantity: 8, unitPrice: 17250, savings: 5250),
      PriceTier(minQuantity: 10, unitPrice: 15000, savings: 7500),
    ],
  }) : totalStock = totalStock ?? availableStock;

  final String id;
  final String sellerId;
  final String productName;
  final String sellerName;
  final int availableStock;
  final int totalStock;
  final List<int> quantityThresholds;
  final bool isActive;
  final PromotionStatus status;
  final String condition;
  final int minGroupTarget;
  final int maxGroupTarget;
  final bool allowBuyerCreatedGroups;
  final DateTime? deadline;
  final String image;
  final int basePrice;
  final int lowestPrice;
  final String location;
  final bool deliveryAvailable;
  final bool isVerifiedSeller;
  final String category;
  final String description;
  final List<PriceTier> tiers;

  bool get isLive => isActive && status == PromotionStatus.active;

  SellerPromotion copyWith({
    String? productName,
    String? sellerName,
    int? availableStock,
    int? totalStock,
    List<int>? quantityThresholds,
    bool? isActive,
    PromotionStatus? status,
    String? condition,
    int? minGroupTarget,
    int? maxGroupTarget,
    bool? allowBuyerCreatedGroups,
    DateTime? deadline,
    bool clearDeadline = false,
    String? image,
    int? basePrice,
    int? lowestPrice,
    String? location,
    bool? deliveryAvailable,
    bool? isVerifiedSeller,
    String? category,
    String? description,
    List<PriceTier>? tiers,
  }) => SellerPromotion(
    id: id,
    sellerId: sellerId,
    productName: productName ?? this.productName,
    sellerName: sellerName ?? this.sellerName,
    availableStock: availableStock ?? this.availableStock,
    totalStock: totalStock ?? this.totalStock,
    quantityThresholds: quantityThresholds ?? this.quantityThresholds,
    isActive: isActive ?? this.isActive,
    status: status ?? this.status,
    condition: condition ?? this.condition,
    minGroupTarget: minGroupTarget ?? this.minGroupTarget,
    maxGroupTarget: maxGroupTarget ?? this.maxGroupTarget,
    allowBuyerCreatedGroups:
        allowBuyerCreatedGroups ?? this.allowBuyerCreatedGroups,
    deadline: clearDeadline ? null : (deadline ?? this.deadline),
    image: image ?? this.image,
    basePrice: basePrice ?? this.basePrice,
    lowestPrice: lowestPrice ?? this.lowestPrice,
    location: location ?? this.location,
    deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
    isVerifiedSeller: isVerifiedSeller ?? this.isVerifiedSeller,
    category: category ?? this.category,
    description: description ?? this.description,
    tiers: tiers ?? this.tiers,
  );

  PriceTier? getUnlockedTier(int currentUnits) {
    PriceTier? matched;
    for (final tier in tiers) {
      if (currentUnits >= tier.minQuantity) {
        matched = tier;
      }
    }
    return matched ?? (tiers.isNotEmpty ? tiers.first : null);
  }

  PriceTier? getNextTier(int currentUnits) {
    for (final tier in tiers) {
      if (currentUnits < tier.minQuantity) {
        return tier;
      }
    }
    return null;
  }
}
