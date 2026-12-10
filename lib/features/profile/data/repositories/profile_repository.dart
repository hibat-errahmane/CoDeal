import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/profile/data/repositories/profile_repo_abstract.dart';
import 'package:codeal/core/constants/algeria_locations.dart';

class ProfileRepository extends AbstractProfileRepo {
  // Singleton pattern.
  ProfileRepository._internal();

  static final ProfileRepository _instance = ProfileRepository._internal();

  static ProfileRepository getInstance() {
    return _instance;
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // ==========================================
  // PRIVATE METHODS
  // ==========================================

  User _requireCurrentUser() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must sign in first.');
    }

    return user;
  }

  Future<UserModel> _getProfileByUid(String uid) async {
    final document = await _users.doc(uid).get();

    final data = document.data();

    if (!document.exists || data == null) {
      throw Exception('User profile not found.');
    }

    return UserModel.fromMap(data);
  }

  Future<UserModel> _requireSeller(String uid) async {
    final profile = await _getProfileByUid(uid);

    if (!profile.isSeller) {
      throw Exception('This action is only available for sellers.');
    }

    return profile;
  }

  void _validateName(String fullName) {
    if (fullName.trim().isEmpty) {
      throw Exception('Full name is required.');
    }
  }

  void _validatePhone(String phoneNumber, {required bool optional}) {
    final phone = phoneNumber.trim();

    if (optional && phone.isEmpty) {
      return;
    }

    if (!RegExp(r'^\+213[567]\d{8}$').hasMatch(phone)) {
      throw Exception('Enter a valid Algerian phone number.');
    }
  }

  void _validateImageUrl(String url) {
    final uri = Uri.tryParse(url.trim());

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw Exception('Invalid image URL.');
    }
  }

  Future<void> _validateLocation(String? wilaya, String? commune) async {
    final normalizedWilaya = wilaya?.trim() ?? '';
    final normalizedCommune = commune?.trim() ?? '';

    if (normalizedWilaya.isEmpty != normalizedCommune.isEmpty) {
      throw Exception('Please select both a wilaya and a commune.');
    }

    if (normalizedWilaya.isEmpty) return;

    final locations = AlgeriaLocations.getInstance();
    await locations.load();

    if (!locations.isValidWilaya(normalizedWilaya)) {
      throw Exception('Invalid wilaya.');
    }

    if (!locations.isValidCommune(
      wilaya: normalizedWilaya,
      commune: normalizedCommune,
    )) {
      throw Exception('The selected commune does not belong to this wilaya.');
    }
  }

  String? _optionalValue(String? value) {
    final normalized = value?.trim();

    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return normalized;
  }

  Future<UserModel> _updateFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {
    if (_requireCurrentUser().uid != uid) {
      throw Exception('Your account session has changed.');
    }

    await _users.doc(uid).update({
      ...fields,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return _getProfileByUid(uid);
  }

  // ==========================================
  // GET PROFILE
  // ==========================================

  @override
  Future<UserModel> getProfile() async {
    final user = _requireCurrentUser();

    return _getProfileByUid(user.uid);
  }

  // ==========================================
  // UPDATE PERSONAL PROFILE
  // ==========================================

  @override
  Future<UserModel> updateProfile({
    required String fullName,
    required String phoneNumber,
    String? wilaya,
    String? commune,
  }) async {
    final user = _requireCurrentUser();

    final profile = await _getProfileByUid(user.uid);

    _validateName(fullName);

    _validatePhone(phoneNumber, optional: profile.isCustomer);

    final fields = <String, dynamic>{
      'fullName': fullName.trim(),
      'phoneNumber': phoneNumber.trim(),
    };

    // Preserve existing location when the old
    // Cubit does not supply location fields.
    if (wilaya != null || commune != null) {
      await _validateLocation(wilaya, commune);

      fields['wilaya'] = _optionalValue(wilaya);
      fields['commune'] = _optionalValue(commune);
    }

    return _updateFields(user.uid, fields);
  }

  // ==========================================
  // UPDATE SELLER PROFILE AND STORE
  // ==========================================

  @override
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
  }) async {
    final user = _requireCurrentUser();

    await _requireSeller(user.uid);

    _validateName(fullName);

    _validatePhone(phoneNumber, optional: false);

    if (storeName.trim().isEmpty) {
      throw Exception('Store name is required.');
    }

    if (storeCategory.trim().isEmpty) {
      throw Exception('Please select a store category.');
    }

    if (wilaya.trim().isEmpty || commune.trim().isEmpty) {
      throw Exception('Please select your store location.');
    }

    await _validateLocation(wilaya, commune);

    return _updateFields(user.uid, {
      // Personal information
      'fullName': fullName.trim(),
      'phoneNumber': phoneNumber.trim(),

      // Store information
      'storeName': storeName.trim(),
      'storeDescription': storeDescription.trim(),
      'storeCategory': storeCategory.trim(),
      'storeWebsite': _optionalValue(storeWebsite),
      'storeAddress': _optionalValue(storeAddress),

      // Store location
      'wilaya': wilaya.trim(),
      'commune': commune.trim(),
    });
  }

  // ==========================================
  // PERSONAL PROFILE PHOTO
  // ==========================================

  @override
  Future<UserModel> updateProfilePhoto(String photoUrl) async {
    final user = _requireCurrentUser();

    _validateImageUrl(photoUrl);

    return _updateFields(user.uid, {'photoUrl': photoUrl.trim()});
  }

  @override
  Future<UserModel> removeProfilePhoto() async {
    final user = _requireCurrentUser();

    return _updateFields(user.uid, {'photoUrl': null});
  }

  // ==========================================
  // SELLER STORE LOGO
  // ==========================================

  @override
  Future<UserModel> updateStoreLogo(String logoUrl) async {
    final user = _requireCurrentUser();

    await _requireSeller(user.uid);

    _validateImageUrl(logoUrl);

    return _updateFields(user.uid, {'storeLogoUrl': logoUrl.trim()});
  }

  @override
  Future<UserModel> removeStoreLogo() async {
    final user = _requireCurrentUser();

    await _requireSeller(user.uid);

    return _updateFields(user.uid, {'storeLogoUrl': null});
  }

  // ==========================================
  // EMAIL VERIFICATION
  // ==========================================

  @override
  Future<bool> isEmailVerified() async {
    final user = _requireCurrentUser();

    await user.reload();

    final refreshedUser = _requireCurrentUser();

    if (refreshedUser.uid != user.uid) {
      throw Exception('Your account session has changed.');
    }

    return refreshedUser.emailVerified;
  }

  @override
  Future<bool> sendEmailVerification() async {
    final user = _requireCurrentUser();

    await user.reload();

    final refreshedUser = _requireCurrentUser();

    if (refreshedUser.uid != user.uid) {
      throw Exception('Your account session has changed.');
    }

    if (refreshedUser.emailVerified) {
      return false;
    }

    await refreshedUser.sendEmailVerification();

    return true;
  }

  // ==========================================
  // CHANGE PASSWORD
  // ==========================================

  @override
  Future<bool> hasPasswordProvider() async {
    final user = _requireCurrentUser();

    return user.providerData.any(
      (provider) => provider.providerId == 'password',
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireCurrentUser();

    final supportsPassword = user.providerData.any(
      (provider) => provider.providerId == 'password',
    );

    if (!supportsPassword) {
      throw Exception('Your account uses an external sign-in provider.');
    }

    final email = user.email;

    if (email == null || email.isEmpty) {
      throw Exception('Email address not found.');
    }

    if (currentPassword.isEmpty) {
      throw Exception('Enter your current password.');
    }

    if (newPassword.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(newPassword) ||
        !RegExp(r'[a-z]').hasMatch(newPassword) ||
        !RegExp(r'[0-9]').hasMatch(newPassword)) {
      throw Exception(
        'Password must contain at least 8 characters, '
        'an uppercase letter, a lowercase letter '
        'and a number.',
      );
    }

    if (currentPassword == newPassword) {
      throw Exception('Your new password must be different.');
    }

    // Verify the user's current password.
    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);

    final currentUser = _requireCurrentUser();

    if (currentUser.uid != user.uid) {
      throw Exception('Your account session has changed.');
    }

    // Update the password securely using Firebase Auth.
    await currentUser.updatePassword(newPassword);
  }
}
