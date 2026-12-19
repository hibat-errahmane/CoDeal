import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';

class FirestoreSellerPromotionRepository extends SellerPromotionRepository {
  FirestoreSellerPromotionRepository({
    required SellerBusinessProfile businessProfile,
    FirebaseFirestore? firestore,
    NotificationRepository? notifications,
  }) : _businessProfile = businessProfile,
       _db = firestore ?? FirebaseFirestore.instance,
       _notifications =
           notifications ?? NotificationRepository(firestore: firestore) {
    _subscription = _promotionsRef.snapshots().listen(
      (snapshot) {
        final updatedPromotions = <SellerPromotion>[];
        final invalidDocuments = <String>[];
        for (final document in snapshot.docs) {
          try {
            updatedPromotions.add(
              SellerPromotion.fromFirestore(document.id, document.data()),
            );
          } catch (error, stackTrace) {
            invalidDocuments.add('${document.id}: $error');
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stackTrace,
                library: 'seller promotions',
                context: ErrorDescription(
                  'while decoding Firestore promotion ${document.id}',
                ),
              ),
            );
          }
        }

        _promotions
          ..clear()
          ..addAll(updatedPromotions);
        _loadError = updatedPromotions.isEmpty && invalidDocuments.isNotEmpty
            ? 'Some promotions could not be read: ${invalidDocuments.join('; ')}'
            : null;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        _loadError = error.toString();
        _isLoading = false;
        notifyListeners();
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'seller promotions',
            context: ErrorDescription(
              'while listening to Firestore promotions',
            ),
          ),
        );
      },
    );
  }

  final FirebaseFirestore _db;
  final NotificationRepository _notifications;
  final List<SellerPromotion> _promotions = [];
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _subscription;
  SellerBusinessProfile _businessProfile;
  String? _loadError;
  bool _isLoading = true;

  CollectionReference<Map<String, dynamic>> get _promotionsRef =>
      _db.collection('promotions');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  @override
  String? get loadError => _loadError;

  @override
  bool get isLoading => _isLoading;

  @override
  SellerBusinessProfile get businessProfile => _businessProfile;

  @override
  List<SellerPromotion> get allPromotions => List.unmodifiable(_promotions);

  @override
  List<SellerPromotion> get activePromotions =>
      List.unmodifiable(_promotions.where((promotion) => promotion.isLive));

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
    if (sellerId != _businessProfile.sellerId) {
      throw const GroupActionException('Invalid seller account.');
    }
    final cleanName = productName.trim();
    if (cleanName.isEmpty || totalStock < 1 || tiers.isEmpty) {
      throw const GroupActionException(
        'Enter a product name, positive stock, and at least one price tier.',
      );
    }
    final sortedTiers = List<PriceTier>.from(tiers)
      ..sort((a, b) => a.minQuantity.compareTo(b.minQuantity));
    if (sortedTiers.any((tier) => tier.minQuantity < 1 || tier.unitPrice < 1)) {
      throw const GroupActionException('Price tiers must be positive.');
    }
    final promotion = SellerPromotion(
      id: '',
      sellerId: sellerId,
      productName: cleanName,
      sellerName: sellerName,
      availableStock: totalStock,
      totalStock: totalStock,
      quantityThresholds: sortedTiers
          .where((tier) => tier.minQuantity > 1)
          .map((tier) => tier.minQuantity)
          .toList(growable: false),
      isActive: !asDraft,
      status: asDraft ? PromotionStatus.draft : PromotionStatus.active,
      condition: condition,
      minGroupTarget: minGroupTarget,
      maxGroupTarget: maxGroupTarget,
      allowBuyerCreatedGroups: allowBuyerCreatedGroups,
      deadline: deadline,
      image: image,
      basePrice: sortedTiers.first.unitPrice,
      lowestPrice: sortedTiers.fold<int>(
        sortedTiers.first.unitPrice,
        (lowest, tier) => tier.unitPrice < lowest ? tier.unitPrice : lowest,
      ),
      location: location,
      deliveryAvailable: deliveryAvailable,
      isVerifiedSeller:
          _businessProfile.verificationState ==
          BusinessVerificationState.verified,
      category: category,
      description: description.trim(),
      tiers: sortedTiers,
    );
    final reference = _promotionsRef.doc();
    await reference.set({
      ..._toFirestoreMap(promotion),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return SellerPromotion.fromFirestore(reference.id, {
      ..._toFirestoreMap(promotion),
      'createdAt': Timestamp.fromDate(DateTime.now()),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Future<SellerPromotion> updatePromotion(SellerPromotion promotion) async {
    _requireOwner(promotion.sellerId);
    final reference = _promotionsRef.doc(promotion.id);
    final snapshot = await reference.get();
    if (!snapshot.exists || snapshot.data() == null) {
      throw const GroupActionException('Promotion not found.');
    }
    await reference.update({
      'title': promotion.productName,
      'description': promotion.description,
      'category': promotion.category,
      'condition': promotion.condition,
      'image': promotion.image,
      'seller': promotion.sellerName,
      'city': promotion.location,
      'wilaya': _businessProfile.wilaya,
      'delivery': promotion.deliveryAvailable ? 'Available' : 'Pickup only',
      'basePrice': promotion.basePrice,
      'tiers': promotion.tiers
          .map(
            (tier) => {
              'minQuantity': tier.minQuantity,
              'pricePerUnit': tier.unitPrice,
            },
          )
          .toList(growable: false),
      'quantityThresholds': promotion.quantityThresholds,
      'stock': promotion.totalStock,
      'deadline': promotion.deadline == null
          ? null
          : Timestamp.fromDate(promotion.deadline!),
      'isActive': promotion.isActive,
      'isFeatured': false,
      'minGroupTarget': promotion.minGroupTarget,
      'maxGroupTarget': promotion.maxGroupTarget,
      'allowBuyerCreatedGroups': promotion.allowBuyerCreatedGroups,
      'isVerifiedSeller': promotion.isVerifiedSeller,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return promotion;
  }

  @override
  Future<SellerPromotion> updateStock({
    required String promotionId,
    required int newTotalStock,
    int committedUnits = 0,
  }) async {
    final reference = _promotionsRef.doc(promotionId);
    final snapshot = await reference.get();
    if (!snapshot.exists || snapshot.data() == null) {
      throw const GroupActionException('Promotion not found.');
    }
    final data = snapshot.data()!;
    _requireOwner(data['sellerId']?.toString() ?? '');
    final reserved = _readInt(data['reservedUnits']);
    if (newTotalStock < reserved || newTotalStock < committedUnits) {
      throw GroupActionException(
        'Stock cannot be reduced below $reserved reserved units.',
      );
    }
    await reference.update({
      'stock': newTotalStock,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return SellerPromotion.fromFirestore(promotionId, {
      ...data,
      'stock': newTotalStock,
    });
  }

  @override
  Future<void> updateBusinessProfile(SellerBusinessProfile profile) async {
    _requireOwner(profile.sellerId);
    await _usersRef.doc(profile.sellerId).set({
      'fullName': profile.ownerName,
      'storeName': profile.storeName,
      'storeDescription': profile.description,
      'storeCategory': profile.category,
      'email': profile.email,
      'phoneNumber': profile.phone,
      'storeAddress': profile.address,
      'wilaya': profile.wilaya,
      'commune': profile.city,
      'storeWebsite': profile.website,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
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
    await _usersRef.doc(_businessProfile.sellerId).update({
      'storeName': businessName,
      'storeAddress': address,
      'email': email,
      'phoneNumber': phone,
      'businessType': businessType,
      'registrationNumber': registrationNumber,
      'taxId': taxId,
      'verificationState': BusinessVerificationState.inReview.name,
      'verificationSubmittedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // Only reached when the update above succeeded. Not awaited, and it
    // never throws, so it cannot block or undo the submission.
    unawaited(
      _notifications.notifyVerificationSubmitted(
        sellerId: _businessProfile.sellerId,
      ),
    );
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
    final field = switch (docKey) {
      'registration' => 'registrationDocUploaded',
      'identity' => 'identityDocUploaded',
      'address' => 'addressDocUploaded',
      _ => throw GroupActionException('Unknown verification document: $docKey'),
    };
    await _usersRef.doc(_businessProfile.sellerId).update({
      field: true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _businessProfile = switch (docKey) {
      'registration' => _businessProfile.copyWith(
        registrationDocUploaded: true,
      ),
      'identity' => _businessProfile.copyWith(identityDocUploaded: true),
      _ => _businessProfile.copyWith(addressDocUploaded: true),
    };
    notifyListeners();
  }

  void _requireOwner(String sellerId) {
    if (sellerId != _businessProfile.sellerId) {
      throw const GroupActionException(
        "You cannot edit another seller's data.",
      );
    }
  }

  Map<String, dynamic> _toFirestoreMap(SellerPromotion promotion) {
    _requireOwner(promotion.sellerId);
    return {
      'sellerId': promotion.sellerId,
      'title': promotion.productName,
      'description': promotion.description,
      'category': promotion.category,
      'condition': promotion.condition,
      'image': promotion.image,
      'seller': promotion.sellerName,
      'city': promotion.location,
      'wilaya': _businessProfile.wilaya,
      'delivery': promotion.deliveryAvailable ? 'Available' : 'Pickup only',
      'basePrice': promotion.basePrice,
      'tiers': promotion.tiers
          .map(
            (tier) => {
              'minQuantity': tier.minQuantity,
              'pricePerUnit': tier.unitPrice,
            },
          )
          .toList(growable: false),
      'stock': promotion.totalStock,
      'reservedUnits': promotion.totalStock - promotion.availableStock,
      'lastGroupId': '',
      'deadline': promotion.deadline == null
          ? null
          : Timestamp.fromDate(promotion.deadline!),
      'isActive': promotion.isActive,
      'isFeatured': false,
      'minGroupTarget': promotion.minGroupTarget,
      'maxGroupTarget': promotion.maxGroupTarget,
      'allowBuyerCreatedGroups': promotion.allowBuyerCreatedGroups,
      'isVerifiedSeller': promotion.isVerifiedSeller,
    };
  }

  static int _readInt(dynamic value) {
    if (value is num && value.isFinite) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
