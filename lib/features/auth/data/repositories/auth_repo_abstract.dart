import 'package:codeal/features/auth/data/models/google_profile_model.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';

class GoogleProfileRequiredException implements Exception {
  final GoogleProfileModel profile;

  const GoogleProfileRequiredException(this.profile);
}

class GoogleSignInCancelledException implements Exception {
  const GoogleSignInCancelledException();
}

abstract class AbstractAuthRepo {
  Future<UserModel> completeGoogleProfile({
    required String fullName,
    required String phoneNumber,
    required String role,
    required bool termsAccepted,
  });

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String role,
    required bool termsAccepted,
  });

  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> signInWithGoogle();

  Future<void> resetPassword(String email);

  Future<UserModel?> getCurrentUser();

  Future<void> sendEmailVerification();

  Future<void> signOut();
}
