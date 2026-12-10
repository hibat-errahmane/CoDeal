import 'package:codeal/features/auth/data/models/google_profile_model.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/data/repositories/auth_repo_abstract.dart';

class AuthRepository extends AbstractAuthRepo {
  // Singleton Pattern
  AuthRepository._internal();

  static final AuthRepository _instance = AuthRepository._internal();

  static AuthRepository getInstance() {
    return _instance;
  }

  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users collection
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // ==========================================
  // 1. CREATE ACCOUNT
  // ==========================================

  @override
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String role,
    required bool termsAccepted,
  }) async {
    final normalizedRole = role.trim().toLowerCase();

    if (normalizedRole != 'customer' && normalizedRole != 'seller') {
      throw Exception('Invalid account role.');
    }

    if (!termsAccepted) {
      throw Exception('You must accept the terms of service.');
    }

    // Create the Firebase Authentication account.
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Account creation failed.');
    }

    // Create the user profile.
    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: fullName.trim(),
      email: firebaseUser.email ?? email.trim(),
      phoneNumber: phoneNumber.trim(),
      role: normalizedRole,
      photoUrl: null,
      termsAccepted: termsAccepted,
    );

    // Convert the model into Firestore data.
    final data = user.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['termsAcceptedAt'] = FieldValue.serverTimestamp();

    // Save the profile using the Firebase UID.
    try {
      await _users.doc(firebaseUser.uid).set(data);
    } catch (_) {
      throw Exception(
        'Authentication account created, but profile '
        'storage could not be confirmed. '
        'Account recovery is required before retrying.',
      );
    }

    // Return the saved profile.
    return await _getUserProfile(firebaseUser.uid);
  }

  // ==========================================
  // 2. SIGN IN
  // ==========================================

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Sign in failed.');
    }

    try {
      return await _getUserProfile(firebaseUser.uid);
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  // ==========================================
  // 3. GOOGLE AUTHENTICATION
  // ==========================================

  @override
  Future<UserModel> signInWithGoogle() async {
    if (!kIsWeb) {
      throw Exception('Google sign-in is not configured for mobile yet.');
    }

    final googleProvider = GoogleAuthProvider();

    googleProvider.setCustomParameters({'prompt': 'select_account'});

    final credential = await _auth.signInWithPopup(googleProvider);

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Google sign-in failed.');
    }

    try {
      final document = await _users.doc(firebaseUser.uid).get();

      final data = document.data();

      // Existing CoDeal user.
      if (document.exists && data != null) {
        return UserModel.fromMap(data);
      }

      // New Google user.
      final profile = GoogleProfileModel(
        uid: firebaseUser.uid,
        fullName: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
        photoUrl: firebaseUser.photoURL,
      );

      throw GoogleProfileRequiredException(profile);
    } on GoogleProfileRequiredException {
      // Keep the user authenticated
      // while they complete their profile.
      rethrow;
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  @override
  Future<UserModel> completeGoogleProfile({
    required String fullName,
    required String phoneNumber,
    required String role,
    required bool termsAccepted,
  }) async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      throw Exception('No authenticated user.');
    }

    final isGoogleUser = firebaseUser.providerData.any(
      (provider) => provider.providerId == 'google.com',
    );

    if (!isGoogleUser) {
      throw Exception('Google authentication is required.');
    }

    final normalizedRole = role.trim().toLowerCase();

    // Validate the full name.
    if (fullName.trim().isEmpty) {
      throw Exception('Please enter your full name.');
    }

    // Validate the phone number.
    if (!RegExp(r'^\+213[567]\d{8}$').hasMatch(phoneNumber.trim())) {
      throw Exception('Enter a valid Algerian phone number.');
    }

    // Validate account role.
    if (!['customer', 'seller'].contains(normalizedRole)) {
      throw Exception('Invalid account role.');
    }

    // Validate terms acceptance.
    if (!termsAccepted) {
      throw Exception('You must accept the terms and privacy policy.');
    }

    final email = firebaseUser.email;

    if (email == null || email.isEmpty) {
      throw Exception('Google email address is missing.');
    }

    // Create the complete user profile.
    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: fullName.trim(),
      email: email,
      phoneNumber: phoneNumber.trim(),
      role: normalizedRole,
      photoUrl: firebaseUser.photoURL,
      termsAccepted: termsAccepted,
    );

    final data = user.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['termsAcceptedAt'] = FieldValue.serverTimestamp();

    final userReference = _users.doc(firebaseUser.uid);

    // Prevent overwriting an existing profile.
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(userReference);

      if (!existing.exists) {
        transaction.set(userReference, data);
      }
    });

    return await _getUserProfile(firebaseUser.uid);
  }

  // ==========================================
  // 4. RESET PASSWORD
  // ==========================================

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ==========================================
  // 5. GET CURRENT USER
  // ==========================================

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = await _auth.authStateChanges().first;

    if (firebaseUser == null) {
      return null;
    }

    final document = await _users.doc(firebaseUser.uid).get();

    final data = document.data();

    if (document.exists && data != null) {
      return UserModel.fromMap(data);
    }

    // Recover an incomplete Google registration.
    final isGoogleUser = firebaseUser.providerData.any(
      (provider) => provider.providerId == 'google.com',
    );

    if (isGoogleUser) {
      throw GoogleProfileRequiredException(
        GoogleProfileModel(
          uid: firebaseUser.uid,
          fullName: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
        ),
      );
    }

    throw Exception('User profile not found. Account recovery is required.');
  }

  // ==========================================
  // 6. EMAIL VERIFICATION
  // ==========================================

  @override
  Future<void> sendEmailVerification() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      throw Exception('No authenticated user.');
    }

    if (!firebaseUser.emailVerified) {
      await firebaseUser.sendEmailVerification();
    }
  }

  // ==========================================
  // 7. SIGN OUT
  // ==========================================

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ==========================================
  // PRIVATE HELPER: GET USER PROFILE
  // ==========================================

  Future<UserModel> _getUserProfile(String uid) async {
    final document = await _users.doc(uid).get();

    final data = document.data();

    if (!document.exists || data == null) {
      throw Exception('User profile not found.');
    }

    return UserModel.fromMap(data);
  }
}
