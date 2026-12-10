import 'package:codeal/features/auth/data/models/google_profile_model.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';

class GoogleProfileRequiredException implements Exception {
  final GoogleProfileModel profile;

  const GoogleProfileRequiredException(this.profile);
}

abstract class AbstractAuthRepo {
  Future<UserModel> completeGoogleProfile({
    required String fullName,
    required String phoneNumber,
    required String role,
    required bool termsAccepted,
  });

  // Create a new account.
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String role,
    required bool termsAccepted,
  });

  // Sign in using email and password.
  Future<UserModel> signIn({required String email, required String password});

  // Sign in using Google.
  Future<UserModel> signInWithGoogle();

  // Send a password reset email.
  Future<void> resetPassword(String email);

  // Retrieve the connected user's profile.
  Future<UserModel?> getCurrentUser();

  // Send an email verification link.
  Future<void> sendEmailVerification();

  // Sign out.
  Future<void> signOut();
}
