import 'package:codeal/features/auth/data/models/user_model.dart';

abstract class AbstractProfileRepo {
  Future<UserModel> getProfile();

  Future<UserModel> updateProfile({
    required String fullName,
    required String phoneNumber,
    String? wilaya,
    String? commune,
  });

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

  Future<UserModel> updateProfilePhoto(String photoUrl);

  Future<UserModel> removeProfilePhoto();

  Future<UserModel> updateStoreLogo(String logoUrl);

  Future<UserModel> removeStoreLogo();

  Future<bool> isEmailVerified();

  Future<bool> sendEmailVerification();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<bool> hasPasswordProvider();
}
