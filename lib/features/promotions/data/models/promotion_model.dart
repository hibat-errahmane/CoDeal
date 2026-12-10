import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:codeal/features/promotions/data/models/price_tier_model.dart';

class PromotionModel {
  // Promotion identification.
  final String id;
  final String title;

  // Seller ownership.
  final String sellerId;

  // Product information.
  final String description;
  final String category;
  final String condition;
  final String image;

  // Seller information.
  final String seller;
  final String city;
  final String? wilaya;

  // Delivery information.
  final String delivery;

  // Price information.
  final double basePrice;
  final List<PriceTierModel> tiers;

  // Stock information.
  final int stock;
  final int reservedUnits;

  // Group information.
  final String lastGroupId;

  // Promotion deadline.
  final DateTime? deadline;

  // Promotion status.
  final bool isActive;
  final bool isFeatured;

  // Group constraints & seller verification.
  final int minGroupTarget;
  final int maxGroupTarget;
  final bool allowBuyerCreatedGroups;
  final bool isVerifiedSeller;

  // Metadata.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PromotionModel({
    required this.id,
    required this.title,
    this.sellerId = '',
    required this.description,
    required this.category,
    required this.condition,
    required this.image,
    required this.seller,
    required this.city,
    this.wilaya,
    required this.delivery,
    required this.basePrice,
    required this.tiers,
    required this.stock,
    this.reservedUnits = 0,
    this.lastGroupId = '',
    this.deadline,
    this.isActive = true,
    this.isFeatured = false,
    this.minGroupTarget = 5,
    this.maxGroupTarget = 12,
    this.allowBuyerCreatedGroups = true,
    this.isVerifiedSeller = false,
    this.createdAt,
    this.updatedAt,
  });

  // ==========================================
  // STOCK INFORMATION
  // ==========================================

  int get availableStock {
    final available = stock - reservedUnits;
    return available > 0 ? available : 0;
  }

  bool get isOutOfStock => availableStock == 0;

  // ==========================================
  // PROMOTION STATUS
  // ==========================================

  bool get isExpired {
    final endDate = deadline;

    if (endDate == null) return false;

    return !endDate.isAfter(DateTime.now());
  }

  bool get isAvailable => isActive && !isExpired && !isOutOfStock;

  // ==========================================
  // PRICE INFORMATION
  // ==========================================

  List<PriceTierModel> get groupTiers {
    final result = tiers.where((tier) => tier.minQuantity > 1).toList();

    result.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    return result;
  }

  PriceTierModel get buyAloneTier {
    return PriceTierModel(minQuantity: 1, pricePerUnit: basePrice);
  }

  List<PriceTierModel> get allPriceOptions {
    return [buyAloneTier, ...groupTiers];
  }

  double get lowestPrice {
    double lowest = basePrice;

    for (final tier in groupTiers) {
      if (tier.pricePerUnit < lowest) {
        lowest = tier.pricePerUnit;
      }
    }

    return lowest;
  }

  double get maximumSavings {
    final savings = basePrice - lowestPrice;
    return savings > 0 ? savings : 0.0;
  }

  double get maximumSavingsPercentage {
    if (basePrice <= 0) return 0;

    return (maximumSavings / basePrice) * 100;
  }

  double priceForQuantity(int totalQuantity) {
    double price = basePrice;

    for (final tier in groupTiers) {
      if (totalQuantity >= tier.minQuantity && tier.pricePerUnit < price) {
        price = tier.pricePerUnit;
      }
    }

    return price;
  }

  bool canSupportTier(PriceTierModel tier) {
    return stock >= tier.minQuantity;
  }

  // ==========================================
  // IMAGE INFORMATION
  // ==========================================

  bool get hasImage => image.trim().isNotEmpty;

  bool get isNetworkImage {
    final uri = Uri.tryParse(image);

    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  bool get isAssetImage => image.startsWith('assets/');

  // ==========================================
  // FIRESTORE MAPPING
  // ==========================================

  factory PromotionModel.fromMap({
    required String id,
    required Map<String, dynamic> map,
  }) {
    final priceTiers = _parseTiers(map['tiers']);

    final basePrice = _readDouble(map['basePrice']);

    if (basePrice <= 0 || !basePrice.isFinite) {
      throw FormatException('Invalid base price for promotion $id.');
    }

    return PromotionModel(
      id: id,

      sellerId: _readString(
        map['sellerId'] ??
            map['sellerUid'] ??
            map['sellerUID'] ??
            map['sellerID'] ??
            map['seller_id'] ??
            map['ownerId'] ??
            map['ownerUid'] ??
            map['owner_id'] ??
            map['userId'] ??
            map['user_id'],
      ),

      title: _readString(
        map['title'] ?? map['name'] ?? map['productName'],
        fallback: 'Untitled promotion',
      ),

      description: _readString(map['description']),

      category: _readString(map['category']),

      condition: _readString(map['condition']),

      image: _readString(map['image'] ?? map['imageUrl']),

      seller: _readString(map['seller']),

      city: _readString(map['city'] ?? map['commune']),

      wilaya: map['wilaya']?.toString(),

      delivery: _readString(map['delivery']),

      basePrice: basePrice,

      tiers: List<PriceTierModel>.unmodifiable(priceTiers),

      stock: _readStock(map),

      reservedUnits: _readInt(
        map['reservedUnits'] ?? map['reserved_units'] ?? map['committedUnits'],
      ),

      lastGroupId: _readString(map['lastGroupId']),

      deadline: _parseDate(map['deadline']),

      isActive: map['isActive'] is bool ? map['isActive'] as bool : true,

      isFeatured: map['isFeatured'] == true,

      minGroupTarget: _readInt(
        map['minGroupTarget'] ??
            (priceTiers.isEmpty ? 5 : priceTiers.first.minQuantity),
      ),

      maxGroupTarget: _readInt(
        map['maxGroupTarget'] ??
            (priceTiers.isEmpty ? 12 : priceTiers.last.minQuantity),
      ),

      allowBuyerCreatedGroups: map['allowBuyerCreatedGroups'] is bool
          ? map['allowBuyerCreatedGroups'] as bool
          : true,

      isVerifiedSeller: map['isVerifiedSeller'] == true,

      createdAt: _parseDate(map['createdAt']),

      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  factory PromotionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw Exception('Promotion document does not exist.');
    }

    return PromotionModel.fromMap(id: document.id, map: data);
  }

  Map<String, dynamic> toMap() {
    return {
      'sellerId': sellerId,
      'title': title,
      'description': description,
      'category': category,
      'condition': condition,
      'image': image,
      'seller': seller,
      'city': city,
      'wilaya': wilaya,
      'delivery': delivery,
      'basePrice': basePrice,

      'tiers': tiers.map((tier) => tier.toMap()).toList(),

      'stock': stock,
      'reservedUnits': reservedUnits,
      'lastGroupId': lastGroupId,

      'isActive': isActive,
      'isFeatured': isFeatured,
      'minGroupTarget': minGroupTarget,
      'maxGroupTarget': maxGroupTarget,
      'allowBuyerCreatedGroups': allowBuyerCreatedGroups,
      'isVerifiedSeller': isVerifiedSeller,

      'deadline': deadline == null ? null : Timestamp.fromDate(deadline!),

      'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),

      'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
    };
  }

  // ==========================================
  // PRIVATE HELPERS
  // ==========================================

  static List<PriceTierModel> _parseTiers(dynamic value) {
    final result = <PriceTierModel>[];

    if (value == null) {
      return result;
    }

    if (value is List) {
      for (final item in value) {
        if (item is! Map) {
          throw const FormatException('Invalid price tier data.');
        }

        result.add(PriceTierModel.fromMap(Map<String, dynamic>.from(item)));
      }
    } else if (value is Map) {
      for (final entry in value.entries) {
        if (entry.value is Map) {
          result.add(
            PriceTierModel.fromMap({
              'minQuantity': entry.key,
              ...Map<String, dynamic>.from(entry.value as Map),
            }),
          );
        } else {
          result.add(
            PriceTierModel.fromMap({
              'minQuantity': entry.key,
              'pricePerUnit': entry.value,
            }),
          );
        }
      }
    } else {
      throw const FormatException('Unsupported price tier format.');
    }

    result.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    return result;
  }

  static String _readString(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;

    final text = value.toString().trim();

    return text.isEmpty ? fallback : text;
  }

  static int _readInt(dynamic value) {
    if (value is num && value.isFinite) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _readStock(Map<String, dynamic> map) {
    final stock = _readInt(
      map['stock'] ??
          map['totalStock'] ??
          map['total_stock'] ??
          map['quantityInStock'] ??
          map['quantity_in_stock'],
    );
    if (stock > 0) return stock;

    // Older promotion documents stored the remaining amount instead of the
    // total. Reconstruct total stock when the reservation count is present.
    final available = _readInt(map['availableStock'] ?? map['available_stock']);
    final reserved = _readInt(
      map['reservedUnits'] ?? map['reserved_units'] ?? map['committedUnits'],
    );
    return available + reserved;
  }

  static double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
