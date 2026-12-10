import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repo_abstract.dart';

class PromotionRepository extends AbstractPromotionRepo {
  PromotionRepository._internal();

  static final PromotionRepository _instance = PromotionRepository._internal();

  static PromotionRepository getInstance() {
    return _instance;
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _promotions =>
      _firestore.collection('promotions');

  // ==========================================
  // GET ALL PROMOTIONS
  // ==========================================

  @override
  Future<List<PromotionModel>> getPromotions() async {
    final snapshot = await _promotions.get();

    return _mapDocuments(snapshot.docs);
  }

  // ==========================================
  // GET PROMOTION BY ID
  // ==========================================

  @override
  Future<PromotionModel> getPromotionById(String id) async {
    if (id.trim().isEmpty) {
      throw Exception('Invalid promotion ID.');
    }

    final document = await _promotions.doc(id).get();

    if (!document.exists || document.data() == null) {
      throw Exception('Promotion not found.');
    }

    return PromotionModel.fromFirestore(document);
  }

  // ==========================================
  // REAL-TIME PROMOTIONS
  // ==========================================

  @override
  Stream<List<PromotionModel>> watchPromotions() {
    return _promotions.snapshots().map(
      (snapshot) => _mapDocuments(snapshot.docs),
    );
  }

  // ==========================================
  // REAL-TIME PROMOTION DETAILS
  // ==========================================

  @override
  Stream<PromotionModel> watchPromotionById(String id) {
    if (id.trim().isEmpty) {
      return Stream.error(Exception('Invalid promotion ID.'));
    }

    return _promotions.doc(id).snapshots().map((document) {
      if (!document.exists || document.data() == null) {
        throw Exception('Promotion not found.');
      }

      return PromotionModel.fromFirestore(document);
    });
  }

  // ==========================================
  // AVAILABLE PROMOTIONS
  // ==========================================

  @override
  Future<List<PromotionModel>> getAvailablePromotions() async {
    final promotions = await getPromotions();

    return promotions.where((promotion) => promotion.isAvailable).toList();
  }

  // ==========================================
  // FEATURED PROMOTIONS
  // ==========================================

  @override
  Future<List<PromotionModel>> getFeaturedPromotions() async {
    final promotions = await getAvailablePromotions();

    final featured = promotions
        .where((promotion) => promotion.isFeatured)
        .toList();

    if (featured.isNotEmpty) {
      return featured;
    }

    final sorted = [...promotions];

    sorted.sort(
      (a, b) =>
          b.maximumSavingsPercentage.compareTo(a.maximumSavingsPercentage),
    );

    return sorted.take(3).toList();
  }

  // ==========================================
  // PROMOTIONS BY CATEGORY
  // ==========================================

  @override
  Future<List<PromotionModel>> getPromotionsByCategory(String category) async {
    final normalizedCategory = category.trim().toLowerCase();

    final promotions = await getAvailablePromotions();

    if (normalizedCategory.isEmpty || normalizedCategory == 'all') {
      return promotions;
    }

    return promotions.where((promotion) {
      return promotion.category.trim().toLowerCase() == normalizedCategory;
    }).toList();
  }

  // ==========================================
  // SELLER: GET PROMOTIONS
  // ==========================================

  @override
  Future<List<PromotionModel>> getSellerPromotions(String sellerId) async {
    _validateSellerId(sellerId);

    final snapshot = await _promotions.get();

    return _mapDocuments(snapshot.docs)
        .where((promotion) => promotion.sellerId == sellerId)
        .toList(growable: false);
  }

  // ==========================================
  // SELLER: REAL-TIME PROMOTIONS
  // ==========================================

  @override
  Stream<List<PromotionModel>> watchSellerPromotions(String sellerId) {
    if (sellerId.trim().isEmpty) {
      return Stream.error(Exception('Invalid seller ID.'));
    }

    return _promotions.snapshots().map(
      (snapshot) =>
          _mapDocuments(snapshot.docs)
              .where((promotion) => promotion.sellerId == sellerId)
              .toList(growable: false),
    );
  }

  // ==========================================
  // SELLER: CREATE PROMOTION
  // ==========================================

  @override
  Future<String> createPromotion(PromotionModel promotion) async {
    _validatePromotion(promotion);

    if (promotion.sellerId.trim().isEmpty) {
      throw Exception('Promotion must have a seller ID.');
    }

    final document = _promotions.doc();

    final data = promotion.toMap();

    data['sellerId'] = promotion.sellerId;
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await document.set(data);

    return document.id;
  }

  // ==========================================
  // SELLER: UPDATE PROMOTION
  // ==========================================

  @override
  Future<void> updatePromotion(PromotionModel promotion) async {
    if (promotion.id.trim().isEmpty) {
      throw Exception('Invalid promotion ID.');
    }

    _validateSellerId(promotion.sellerId);
    _validatePromotion(promotion);

    final reference = _promotions.doc(promotion.id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception('Promotion not found.');
      }

      final existing = snapshot.data()!;

      if (existing['sellerId'] != promotion.sellerId) {
        throw Exception('You cannot modify another seller promotion.');
      }

      // Protect group reservation information.
      if (promotion.reservedUnits != _readInt(existing['reservedUnits']) ||
          promotion.lastGroupId !=
              (existing['lastGroupId']?.toString() ?? '')) {
        throw Exception(
          'Reserved stock and group information cannot be modified here.',
        );
      }

      final data = promotion.toMap();

      // Keep original ownership and creation date.
      data['sellerId'] = promotion.sellerId;
      data['createdAt'] = existing['createdAt'];
      data['updatedAt'] = FieldValue.serverTimestamp();

      transaction.update(reference, data);
    });
  }

  // ==========================================
  // SELLER: PAUSE / REACTIVATE
  // ==========================================

  @override
  Future<void> setPromotionActive(
    String promotionId,
    String sellerId,
    bool isActive,
  ) async {
    _validateSellerId(sellerId);

    if (promotionId.trim().isEmpty) {
      throw Exception('Invalid promotion ID.');
    }

    final reference = _promotions.doc(promotionId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception('Promotion not found.');
      }

      if (snapshot.data()!['sellerId'] != sellerId) {
        throw Exception('You cannot modify another seller promotion.');
      }

      transaction.update(reference, {
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ==========================================
  // SELLER: DELETE PROMOTION
  // ==========================================

  @override
  Future<void> deletePromotion(String promotionId, String sellerId) async {
    _validateSellerId(sellerId);

    if (promotionId.trim().isEmpty) {
      throw Exception('Invalid promotion ID.');
    }

    final reference = _promotions.doc(promotionId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception('Promotion not found.');
      }

      final data = snapshot.data()!;

      if (data['sellerId'] != sellerId) {
        throw Exception('You cannot delete another seller promotion.');
      }

      final reservedUnits = _readInt(data['reservedUnits']);

      if (reservedUnits > 0) {
        throw Exception(
          'This promotion has reserved units. '
          'It cannot be deleted while groups are using its stock.',
        );
      }

      transaction.delete(reference);
    });
  }

  // ==========================================
  // PRIVATE VALIDATION
  // ==========================================

  void _validateSellerId(String sellerId) {
    if (sellerId.trim().isEmpty) {
      throw Exception('Invalid seller ID.');
    }
  }

  void _validatePromotion(PromotionModel promotion) {
    if (promotion.title.trim().isEmpty) {
      throw Exception('Product title is required.');
    }

    if (promotion.basePrice <= 0 || !promotion.basePrice.isFinite) {
      throw Exception('Invalid product price.');
    }

    if (promotion.stock <= 0) {
      throw Exception('Stock must be greater than zero.');
    }

    if (promotion.reservedUnits < 0 ||
        promotion.reservedUnits > promotion.stock) {
      throw Exception('Invalid reserved stock.');
    }

    final quantities = <int>{};

    for (final tier in promotion.groupTiers) {
      if (tier.minQuantity <= 1 || tier.minQuantity > promotion.stock) {
        throw Exception('Invalid group quantity.');
      }

      if (!quantities.add(tier.minQuantity)) {
        throw Exception('Duplicate group quantity.');
      }

      if (tier.pricePerUnit <= 0 ||
          !tier.pricePerUnit.isFinite ||
          tier.pricePerUnit >= promotion.basePrice) {
        throw Exception('Invalid group price.');
      }
    }
  }

  int _readInt(dynamic value) {
    if (value is num && value.isFinite) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  // ==========================================
  // PRIVATE FIRESTORE MAPPING
  // ==========================================

  List<PromotionModel> _mapDocuments(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    final promotions = <PromotionModel>[];
    for (final document in documents) {
      try {
        promotions.add(PromotionModel.fromFirestore(document));
      } catch (error, stackTrace) {
        // A single legacy or malformed Firestore document must not prevent
        // every valid promotion from appearing in seller and buyer screens.
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: FormatException(
              'Unable to read promotion ${document.id}: $error',
            ),
            stack: stackTrace,
            library: 'promotions',
            context: ErrorDescription(
              'while decoding Firestore promotion ${document.id}',
            ),
          ),
        );
      }
    }

    promotions.sort((a, b) {
      final first = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

      final second = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

      final comparison = second.compareTo(first);

      if (comparison != 0) {
        return comparison;
      }

      return a.id.compareTo(b.id);
    });

    return promotions;
  }
}
