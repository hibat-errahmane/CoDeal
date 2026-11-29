import 'package:cloud_firestore/cloud_firestore.dart';

import 'price_tier_model.dart';

class PromotionModel {
  // Promotion identification.
  final String id;
  final String title;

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

  // Optional promotion metadata.
  final bool isFeatured;
  final DateTime? createdAt;

  const PromotionModel({
    required this.id,
    required this.title,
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
    this.isFeatured = false,
    this.createdAt,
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

  bool get isAvailable => !isExpired && !isOutOfStock;

  // ==========================================
  // PRICE INFORMATION
  // ==========================================

  // Return only group-buying tiers.
  List<PriceTierModel> get groupTiers {
    final result = tiers.where((tier) => tier.minQuantity > 1).toList();

    result.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    return result;
  }

  // Return the individual purchase option.
  PriceTierModel get buyAloneTier {
    return PriceTierModel(minQuantity: 1, pricePerUnit: basePrice);
  }

  // Return all available pricing options.
  List<PriceTierModel> get allPriceOptions {
    return [buyAloneTier, ...groupTiers];
  }

  // Find the lowest advertised price.
  double get lowestPrice {
    double lowest = basePrice;

    for (final tier in groupTiers) {
      if (tier.pricePerUnit < lowest) {
        lowest = tier.pricePerUnit;
      }
    }

    return lowest;
  }

  // Find the maximum possible savings per unit.
  double get maximumSavings {
    final savings = basePrice - lowestPrice;

    return savings > 0 ? savings : 0.0;
  }

  double get maximumSavingsPercentage {
    if (basePrice <= 0) return 0;

    return (maximumSavings / basePrice) * 100;
  }

  // Find the lowest applicable price based on
  // the total group quantity.
  double priceForQuantity(int totalQuantity) {
    double price = basePrice;

    for (final tier in groupTiers) {
      if (totalQuantity >= tier.minQuantity && tier.pricePerUnit < price) {
        price = tier.pricePerUnit;
      }
    }

    return price;
  }

  // Check whether a tier's target quantity
  // can fit within the promotion's total stock.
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

      stock: _readInt(map['stock']),

      reservedUnits: _readInt(map['reservedUnits']),

      lastGroupId: _readString(map['lastGroupId']),

      deadline: _parseDate(map['deadline']),

      isFeatured: map['isFeatured'] == true,

      createdAt: _parseDate(map['createdAt']),
    );
  }

  // Create a promotion directly from Firestore.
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
      'isFeatured': isFeatured,

      'deadline': deadline == null ? null : Timestamp.fromDate(deadline!),

      'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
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

    // Support tiers stored as an array of maps.
    if (value is List) {
      for (final item in value) {
        if (item is! Map) {
          throw const FormatException('Invalid price tier data.');
        }

        result.add(PriceTierModel.fromMap(Map<String, dynamic>.from(item)));
      }
    }
    // Support tiers stored as a map,
    // with quantity as the key.
    else if (value is Map) {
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
