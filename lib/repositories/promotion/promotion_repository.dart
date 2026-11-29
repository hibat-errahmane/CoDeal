import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/promotion_model.dart';
import 'promotion_repo_abstract.dart';

class PromotionRepository extends AbstractPromotionRepo {
  // Singleton pattern.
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

    // Prioritize explicitly featured promotions.
    if (featured.isNotEmpty) {
      return featured;
    }

    // Fallback for existing Firestore documents
    // that do not contain the isFeatured field.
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
  // PRIVATE FIRESTORE MAPPING
  // ==========================================

  List<PromotionModel> _mapDocuments(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    final promotions = documents.map((document) {
      try {
        return PromotionModel.fromFirestore(document);
      } catch (error) {
        throw FormatException(
          'Unable to read promotion '
          '${document.id}: $error',
        );
      }
    }).toList();

    // Display newest promotions first when
    // creation dates are available.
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
