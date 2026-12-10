
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:codeal/features/buyer/data/models/buyer_request.dart';

class FirestoreBuyerRequestRepository {
  FirestoreBuyerRequestRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('buyer_requests');

  // ==========================================
  // PUBLISH BUYER REQUEST
  // ==========================================

  Future<String> publishRequest({
    required String productName,
    required String description,
    required String category,
    required String condition,
    required int participantGoal,
    required int initialQuantity,
    required int targetQuantity,
    required String wilaya,
    required String city,
    required bool deliveryAvailable,
    required DateTime? deadline,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must sign in first.');
    }

    final cleanName = productName.trim();

    if (cleanName.isEmpty) {
      throw Exception('Enter a product name.');
    }

    if (participantGoal < 2) {
      throw Exception('At least two participants are required.');
    }

    if (initialQuantity < 1 ||
        initialQuantity > targetQuantity) {
      throw Exception('Invalid group quantity.');
    }

    if (targetQuantity < 1) {
      throw Exception('Invalid target quantity.');
    }

    if (deadline != null && !deadline.isAfter(DateTime.now())) {
      throw Exception('Choose a future deadline.');
    }

    // Retrieve buyer profile.
    final userDocument = await _db
        .collection('users')
        .doc(user.uid)
        .get();

    final userData = userDocument.data();

    final buyerName =
        userData?['fullName']?.toString().trim() ?? '';

    if (!userDocument.exists || buyerName.isEmpty) {
      throw Exception(
        'Complete your profile before publishing a request.',
      );
    }

    // Create a new Firestore document.
    final requestRef = _requests.doc();

    await requestRef.set({
      'buyerId': user.uid,
      'buyerName': buyerName,

      'productName': cleanName,
      'description': description.trim(),
      'category': category,
      'condition': condition,

      'participantGoal': participantGoal,
      'initialQuantity': initialQuantity,
      'targetQuantity': targetQuantity,

      'wilaya': wilaya.trim(),
      'city': city.trim(),

      'deliveryAvailable': deliveryAvailable,

      'deadline': deadline == null
          ? null
          : Timestamp.fromDate(deadline),

      'status': 'active',
      'moderationStatus': 'visible',

      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return requestRef.id;
  }

  // ==========================================
  // WATCH ALL BUYER REQUESTS (ADMIN)
  // ==========================================

  Stream<List<BuyerRequest>> watchRequests() {
    return _requests.snapshots().map((snapshot) {
      final requests = snapshot.docs
          .map((document) => BuyerRequest.fromFirestore(document))
          .toList();

      requests.sort((a, b) {
        final dateA = a.createdAt ??
            DateTime.fromMillisecondsSinceEpoch(0);

        final dateB = b.createdAt ??
            DateTime.fromMillisecondsSinceEpoch(0);

        return dateB.compareTo(dateA);
      });

      return requests;
    });
  }

  // ==========================================
  // WATCH REQUESTS BY BUYER
  // ==========================================

  Stream<List<BuyerRequest>> watchRequestsByBuyer(
    String buyerId,
  ) {
    return _requests
        .where('buyerId', isEqualTo: buyerId)
        .snapshots()
        .map((snapshot) {
          final requests = snapshot.docs
              .map(
                (document) => BuyerRequest.fromFirestore(document),
              )
              .toList();

          requests.sort((a, b) {
            final dateA = a.createdAt ??
                DateTime.fromMillisecondsSinceEpoch(0);

            final dateB = b.createdAt ??
                DateTime.fromMillisecondsSinceEpoch(0);

            return dateB.compareTo(dateA);
          });

          return requests;
        });
  }

  // ==========================================
  // GET ONE REQUEST
  // ==========================================

  Future<BuyerRequest?> getRequestById(String requestId) async {
    final document = await _requests.doc(requestId).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return BuyerRequest.fromFirestore(document);
  }
}
