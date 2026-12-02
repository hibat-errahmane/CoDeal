import 'package:cloud_firestore/cloud_firestore.dart';

import 'promotion_rules.dart';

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
    this.image = '',
    this.basePrice = 0,
    this.lowestPrice = 0,
    this.location = '',
    this.deliveryAvailable = true,
    this.isVerifiedSeller = false,
    this.hasStockDataWarning = false,
    this.category = 'Other',
    this.description = '',
    this.tiers = const [],
    this.promotionRule,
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
  final bool hasStockDataWarning;
  final String category;
  final String description;
  final List<PriceTier> tiers;

  /// F7: optional seller promotion rule ("Buy 3, the 3rd is free").
  /// null = this promotion uses the quantity tiers above, as before.
  final PromotionRule? promotionRule;

  /// True when this promotion uses a seller promotion rule instead of tiers.
  bool get hasPromotionRule => promotionRule != null;

  /// Tier pricing or seller promotion: each deal uses exactly one.
  PricingMethod get pricingMethod => PricingMethod.of(promotionRule);

  factory SellerPromotion.fromFirestore(String id, Map<String, dynamic> map) {
    final basePrice = _readPositiveInt(
      map['basePrice'] ??
          map['price'] ??
          map['originalPrice'] ??
          map['unitPrice'] ??
          0,
      'basePrice',
      fallback: 1,
    );
    final reserved = _readInt(
      map['reservedUnits'] ??
          map['reserved_units'] ??
          map['committedUnits'] ??
          0,
      'reservedUnits',
      defaultValue: 0,
    ).clamp(0, 1000000);
    final storedStock =
        map['stock'] ??
        map['totalStock'] ??
        map['total_stock'] ??
        map['quantityInStock'] ??
        map['quantity_in_stock'];
    final stock = storedStock == null && map['availableStock'] != null
        ? _readPositiveInt(
                map['availableStock'],
                'availableStock',
                fallback: 1,
              ) +
              reserved
        : storedStock == null && map['available_stock'] != null
        ? _readPositiveInt(
                map['available_stock'],
                'available_stock',
                fallback: 1,
              ) +
              reserved
        : _readPositiveInt(storedStock, 'stock', fallback: 1);
    final sellerId = _firstNonEmpty([
      map['sellerId'],
      map['sellerUid'],
      map['sellerUID'],
      map['sellerID'],
      map['seller_id'],
      map['ownerId'],
      map['ownerUid'],
      map['owner_id'],
      map['userId'],
      map['user_id'],
      map['createdBy'],
      map['created_by'],
    ]);
    final effectiveSellerId = sellerId.isNotEmpty ? sellerId : 'unknown_seller';

    final rawTiers = map['tiers'];
    final tiers = <PriceTier>[];
    final tierEntries = rawTiers is List
        ? rawTiers
        : rawTiers is Map
        ? rawTiers.entries
              .map(
                (entry) => {'minQuantity': entry.key, 'unitPrice': entry.value},
              )
              .toList()
        : const [];
    for (final rawTier in tierEntries) {
      if (rawTier is! Map) {
        throw FormatException('Invalid price tier data for promotion $id.');
      }
      final tier = Map<String, dynamic>.from(rawTier);
      final quantity = _readPositiveInt(
        tier['minQuantity'] ?? tier['minQty'] ?? tier['quantity'],
        'tier quantity',
      );
      final price = _readPositiveInt(
        tier['unitPrice'] ?? tier['pricePerUnit'] ?? tier['price'],
        'tier price',
      );
      tiers.add(
        PriceTier(
          minQuantity: quantity,
          unitPrice: price,
          savings: (basePrice - price).clamp(0, basePrice).toInt(),
        ),
      );
    }
    tiers.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    final promotionRule = PromotionRule.fromMap(map['promotionRule']);
    final thresholds = promotionRule != null
        // Rule promotions: the group target is the group's maximum size,
        // starting at the units the promotion needs.
        ? groupTargetOptions(
            promotionRule,
            _readInt(map['maxGroupTarget'] ?? 12, 'maxGroupTarget'),
          )
        : tiers
              .where((tier) => tier.minQuantity > 1)
              .map((tier) => tier.minQuantity)
              .toList(growable: false);
    final active = map['isActive'] is bool ? map['isActive'] as bool : true;
    final deadline = _readDate(map['deadline']);
    final status = !active
        ? PromotionStatus.draft
        : deadline != null && !deadline.isAfter(DateTime.now())
        ? PromotionStatus.ended
        : PromotionStatus.active;
    final lowestPrice = tiers.fold<int>(
      basePrice,
      (lowest, tier) => tier.unitPrice < lowest ? tier.unitPrice : lowest,
    );

    return SellerPromotion(
      id: id,
      sellerId: effectiveSellerId,
      productName:
          map['title']?.toString() ??
          map['name']?.toString() ??
          map['productName']?.toString() ??
          'Untitled promotion',
      sellerName:
          map['seller']?.toString() ??
          map['sellerName']?.toString() ??
          'Seller',
      availableStock: (stock - reserved).clamp(0, stock).toInt(),
      totalStock: stock,
      quantityThresholds: thresholds,
      isActive: active,
      status: status,
      condition: map['condition']?.toString() ?? 'New',
      minGroupTarget: _readInt(
        map['minGroupTarget'] ?? (thresholds.isEmpty ? 2 : thresholds.first),
        'minGroupTarget',
      ),
      maxGroupTarget: _readInt(
        map['maxGroupTarget'] ?? (thresholds.isEmpty ? 12 : thresholds.last),
        'maxGroupTarget',
      ),
      allowBuyerCreatedGroups: map['allowBuyerCreatedGroups'] is bool
          ? map['allowBuyerCreatedGroups'] as bool
          : true,
      deadline: deadline,
      image: map['image']?.toString() ?? map['imageUrl']?.toString() ?? '',
      basePrice: basePrice,
      lowestPrice: lowestPrice,
      location: map['city']?.toString() ?? map['commune']?.toString() ?? '',
      deliveryAvailable: _readDelivery(map['delivery']),
      isVerifiedSeller: map['isVerifiedSeller'] == true,
      hasStockDataWarning: reserved > stock,
      category: map['category']?.toString() ?? 'Other',
      description: map['description']?.toString() ?? '',
      tiers: tiers,
      promotionRule: promotionRule,
    );
  }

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
    bool? hasStockDataWarning,
    String? category,
    String? description,
    List<PriceTier>? tiers,
    PromotionRule? promotionRule,
    bool clearPromotionRule = false,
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
    hasStockDataWarning: hasStockDataWarning ?? this.hasStockDataWarning,
    category: category ?? this.category,
    description: description ?? this.description,
    tiers: tiers ?? this.tiers,
    promotionRule: clearPromotionRule
        ? null
        : (promotionRule ?? this.promotionRule),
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

String _firstNonEmpty(Iterable<dynamic> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return '';
}

int _readPositiveInt(dynamic value, String field, {int fallback = 1}) {
  final number = _readInt(value, field, defaultValue: fallback);
  return number > 0 ? number : fallback;
}

int _readInt(dynamic value, String field, {int defaultValue = 0}) {
  if (value is num && value.isFinite) {
    return value.round();
  }
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed.round();
  }
  return defaultValue;
}

DateTime? _readDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

bool _readDelivery(dynamic value) {
  if (value is bool) return value;
  final normalized = value?.toString().trim().toLowerCase();
  return normalized == 'available' ||
      normalized == 'yes' ||
      normalized == 'true' ||
      normalized == 'delivery available';
}
