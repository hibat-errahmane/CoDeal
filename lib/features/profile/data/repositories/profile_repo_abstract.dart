import 'package:codeal/features/auth/data/models/user_model.dart';

abstract class AbstractProfileRepo {
  // Retrieve the current user's profile.
  Future<UserModel> getProfile();

  // Update common personal information.
  Future<UserModel> updateProfile({
    required String fullName,
    required String phoneNumber,
    String? wilaya,
    String? commune,
  });

  // Update seller store information.
  Future<UserModel> updateSellerProfile({
    required String fullName,
    required String phoneNumber,
    required String storeName,
    required String storeDescription,
    required String storeCategory,
    required String storeWebsite,
    required String storeAddress,
    required String wilaya,
    required String commune,
  });

  // Change the personal profile photo.
  Future<UserModel> updateProfilePhoto(String photoUrl);

  // Remove the personal profile photo.
  Future<UserModel> removeProfilePhoto();

  // Change the seller's store logo.
  Future<UserModel> updateStoreLogo(String logoUrl);

  // Remove the seller's store logo.
  Future<UserModel> removeStoreLogo();

  // Check email verification.
  Future<bool> isEmailVerified();

  // Send an email verification link.
  Future<bool> sendEmailVerification();

  // Change the current password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  // Check whether password authentication is available.
  Future<bool> hasPasswordProvider();
}
