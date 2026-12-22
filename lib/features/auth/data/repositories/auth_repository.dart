import 'dart:async';

import 'package:codeal/features/auth/data/models/google_profile_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/data/repositories/auth_repo_abstract.dart';

class AuthRepository extends AbstractAuthRepo {
  AuthRepository._internal();

  static final AuthRepository _instance = AuthRepository._internal();

  static AuthRepository getInstance() {
    return _instance;
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Web OAuth client ID (Firebase/Google Cloud). Required by google_sign_in v7
  // on Android to obtain an ID token for Firebase credential exchange.
  static const String _googleServerClientId =
      '266997214865-3fnng7b9p8j8evr0rkr8v4ikaspocho8.apps.googleusercontent.com';

  bool _googleInitialized = false;

  Future<void>? _googleInitialization;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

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

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Account creation failed.');
    }

    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: fullName.trim(),
      email: firebaseUser.email ?? email.trim(),
      phoneNumber: phoneNumber.trim(),
      role: normalizedRole,
      photoUrl: null,
      termsAccepted: termsAccepted,
    );

    final data = user.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    data['termsAcceptedAt'] = FieldValue.serverTimestamp();

    try {
      await _users.doc(firebaseUser.uid).set(data);
    } catch (e) {
      // Avoid leaving an orphaned Auth account when Firestore profile creation fails.
      try {
        await firebaseUser.delete();
      } catch (_) {
        try {
          await _auth.signOut();
        } catch (_) {}
      }
      throw Exception(
        'Account could not be created because profile storage failed. '
        'Please try again. (${e.toString()})',
      );
    }

    return await _getUserProfile(firebaseUser.uid);
  }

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

  @override
  Future<UserModel> signInWithGoogle() async {
    final UserCredential credential;
    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      googleProvider.setCustomParameters({'prompt': 'select_account'});
      try {
        credential = await _auth.signInWithPopup(googleProvider);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          throw const GoogleSignInCancelledException();
        }
        rethrow;
      }
    } else {
      credential = await _signInWithGoogleMobile();
    }

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Google sign-in failed.');
    }

    try {
      final document = await _users.doc(firebaseUser.uid).get();

      final data = document.data();

      if (document.exists && data != null) {
        final existingUser = UserModel.fromFirestore(document.id, data);
        await _refreshGoogleProfileIfNeeded(firebaseUser, existingUser);
        return await _getUserProfile(firebaseUser.uid);
      }

      final profile = GoogleProfileModel(
        uid: firebaseUser.uid,
        fullName: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
        photoUrl: firebaseUser.photoURL,
      );

      throw GoogleProfileRequiredException(profile);
    } on GoogleProfileRequiredException {
      rethrow;
    } catch (_) {
      await _safeSignOutAfterFailedProfileLoad();
      rethrow;
    }
  }

  Future<UserCredential> _signInWithGoogleMobile() async {
    // Fallback-friendly: try native Google Sign-In first, then Firebase provider flow.
    try {
      if (!_supportsGoogleAuthenticate()) {
        return await _signInWithGoogleProvider();
      }

      await _ensureGoogleInitialized();

      final GoogleSignInAccount account = await _googleSignIn.authenticate();

      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception(
          'Google sign-in did not return a valid ID token. '
          'Check Firebase SHA-1/SHA-256, google-services.json, and Google Sign-In configuration.',
        );
      }

      String? accessToken;
      try {
        final authorization = await account.authorizationClient
            .authorizationForScopes(const <String>[]);
        accessToken = authorization?.accessToken;
      } catch (_) {
        accessToken = null;
      }

      final oauthCredential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      return await _auth.signInWithCredential(oauthCredential);
    } on GoogleSignInCancelledException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw const GoogleSignInCancelledException();
      }
      // Config/native issues: fallback to Firebase provider-based sign-in.
      debugPrint('[Auth] Native Google sign-in failed (${e.code}): ${e.description}');
      return await _signInWithGoogleProvider();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request' ||
          e.code == 'web-context-canceled') {
        throw const GoogleSignInCancelledException();
      }
      rethrow;
    } catch (e) {
      debugPrint('[Auth] Native Google sign-in failed: $e');
      return await _signInWithGoogleProvider();
    }
  }

  Future<UserCredential> _signInWithGoogleProvider() async {
    final googleProvider = GoogleAuthProvider();
    googleProvider.setCustomParameters({'prompt': 'select_account'});
    try {
      return await _auth.signInWithProvider(googleProvider);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request' ||
          e.code == 'web-context-canceled') {
        throw const GoogleSignInCancelledException();
      }
      rethrow;
    }
  }

  bool _supportsGoogleAuthenticate() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    _googleInitialization ??= _googleSignIn.initialize(
      serverClientId: _googleServerClientId,
    );
    await _googleInitialization;
    _googleInitialized = true;
  }

  Future<void> _refreshGoogleProfileIfNeeded(
    User firebaseUser,
    UserModel existingUser,
  ) async {
    final updates = <String, dynamic>{};

    final photoUrl = firebaseUser.photoURL;
    if (photoUrl != null &&
        photoUrl.isNotEmpty &&
        photoUrl != existingUser.photoUrl) {
      updates['photoUrl'] = photoUrl;
    }

    final displayName = firebaseUser.displayName?.trim();
    if ((existingUser.fullName.trim().isEmpty) &&
        displayName != null &&
        displayName.isNotEmpty) {
      updates['fullName'] = displayName;
    }

    if (updates.isEmpty) return;

    updates['updatedAt'] = FieldValue.serverTimestamp();
    await _users.doc(firebaseUser.uid).update(updates);
  }

  Future<void> _safeSignOutAfterFailedProfileLoad() async {
    try {
      await signOut();
    } catch (_) {}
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

    if (fullName.trim().isEmpty) {
      throw Exception('Please enter your full name.');
    }

    if (!RegExp(r'^\+213[567]\d{8}$').hasMatch(phoneNumber.trim())) {
      throw Exception('Enter a valid Algerian phone number.');
    }

    if (!['customer', 'seller'].contains(normalizedRole)) {
      throw Exception('Invalid account role.');
    }

    if (!termsAccepted) {
      throw Exception('You must accept the terms and privacy policy.');
    }

    final email = firebaseUser.email;

    if (email == null || email.isEmpty) {
      throw Exception('Google email address is missing.');
    }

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

    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(userReference);

      if (!existing.exists) {
        transaction.set(userReference, data);
      }
    });

    return await _getUserProfile(firebaseUser.uid);
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = await _auth.authStateChanges().first;

    if (firebaseUser == null) {
      return null;
    }

    final document = await _users.doc(firebaseUser.uid).get();

    final data = document.data();

    if (document.exists && data != null) {
      return UserModel.fromFirestore(document.id, data);
    }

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

  @override
  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await _googleSignIn.signOut();
      }
    } catch (_) {}

    await _auth.signOut();
  }

  Future<UserModel> _getUserProfile(String uid) async {
    final document = await _users.doc(uid).get();

    final data = document.data();

    if (!document.exists || data == null) {
      throw Exception('User profile not found.');
    }

    return UserModel.fromFirestore(document.id, data);
  }
}
