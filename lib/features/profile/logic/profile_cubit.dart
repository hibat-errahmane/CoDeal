import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';

import 'package:codeal/features/profile/data/repositories/profile_repo_abstract.dart';
import 'package:codeal/features/profile/data/repositories/profile_repository.dart';

import 'package:codeal/features/profile/logic/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final AbstractProfileRepo repo;

  ProfileCubit({AbstractProfileRepo? repository})
    : repo = repository ?? ProfileRepository.getInstance(),
      super(const ProfileInitial());

  UserModel? _user;

  bool _emailVerified = false;
  bool _hasPasswordProvider = false;
  bool _isBusy = false;

  // ==========================================
  // LOAD PROFILE
  // ==========================================

  Future<void> loadProfile() async {
    if (_isBusy || isClosed) return;

    _isBusy = true;

    // Clear previously cached account information.
    _user = null;
    _emailVerified = false;
    _hasPasswordProvider = false;

    emit(const ProfileLoading());

    try {
      _user = await repo.getProfile();

      _emailVerified = await repo.isEmailVerified();

      _hasPasswordProvider = await repo.hasPasswordProvider();

      _emitLoaded();
    } catch (e) {
      _emitError(e);
    } finally {
      _isBusy = false;
    }
  }

  // ==========================================
  // VALIDATION
  // ==========================================

  bool _validatePersonalDetails({
    required String fullName,
    required String phoneNumber,
    required bool optionalPhone,
  }) {
    if (fullName.trim().isEmpty) {
      _emitError(Exception('Full name is required.'));
      return false;
    }

    final phone = phoneNumber.trim();

    if (optionalPhone && phone.isEmpty) {
      return true;
    }

    if (!RegExp(r'^\+213[567]\d{8}$').hasMatch(phone)) {
      _emitError(Exception('Enter a valid Algerian phone number.'));
      return false;
    }

    return true;
  }

  bool _validateLocation(String? wilaya, String? commune) {
    final hasWilaya = wilaya != null && wilaya.trim().isNotEmpty;

    final hasCommune = commune != null && commune.trim().isNotEmpty;

    if (hasWilaya != hasCommune) {
      _emitError(Exception('Please select both a wilaya and a commune.'));

      return false;
    }

    return true;
  }

  bool _canOperate() {
    if (_isBusy || isClosed) return false;

    if (_user == null) {
      _emitError(Exception('Please load your profile first.'));
      return false;
    }

    return true;
  }

  bool _requireSeller() {
    if (!_canOperate()) return false;

    if (!_user!.isSeller) {
      _emitError(Exception('This action is only available for sellers.'));

      return false;
    }

    return true;
  }

  // ==========================================
  // UPDATE CUSTOMER PROFILE
  // ==========================================

  Future<void> updateProfile({
    required String fullName,
    required String phoneNumber,
    String? wilaya,
    String? commune,
  }) async {
    if (!_canOperate()) return;

    if (!_validatePersonalDetails(
      fullName: fullName,
      phoneNumber: phoneNumber,
      optionalPhone: _user!.isCustomer,
    )) {
      return;
    }

    if (!_validateLocation(wilaya, commune)) {
      return;
    }

    await _runProfileOperation(
      operation: () => repo.updateProfile(
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        wilaya: wilaya?.trim(),
        commune: commune?.trim(),
      ),
      successState: (user) => ProfileUpdated(
        user: user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  // ==========================================
  // UPDATE SELLER PROFILE AND STORE
  // ==========================================

  Future<void> updateSellerProfile({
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
    if (!_requireSeller()) return;

    if (!_validatePersonalDetails(
      fullName: fullName,
      phoneNumber: phoneNumber,
      optionalPhone: false,
    )) {
      return;
    }

    if (storeName.trim().isEmpty) {
      _emitError(Exception('Store name is required.'));
      return;
    }

    if (storeCategory.trim().isEmpty) {
      _emitError(Exception('Please select a store category.'));
      return;
    }

    if (wilaya.trim().isEmpty || commune.trim().isEmpty) {
      _emitError(Exception('Please select your store location.'));
      return;
    }

    await _runProfileOperation(
      operation: () => repo.updateSellerProfile(
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        storeName: storeName.trim(),
        storeDescription: storeDescription.trim(),
        storeCategory: storeCategory.trim(),
        storeWebsite: storeWebsite.trim(),
        storeAddress: storeAddress.trim(),
        wilaya: wilaya.trim(),
        commune: commune.trim(),
      ),
      successState: (user) => ProfileUpdated(
        user: user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  // ==========================================
  // PERSONAL PROFILE PHOTO
  // ==========================================

  Future<void> updateProfilePhoto(String photoUrl) async {
    if (!_canOperate()) return;

    await _runProfileOperation(
      operation: () => repo.updateProfilePhoto(photoUrl.trim()),
      successState: (user) => ProfilePhotoUpdated(
        user: user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  Future<void> removeProfilePhoto() async {
    if (!_canOperate()) return;

    await _runProfileOperation(
      operation: repo.removeProfilePhoto,
      successState: (user) => ProfilePhotoUpdated(
        user: user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  // ==========================================
  // STORE LOGO
  // ==========================================

  Future<void> updateStoreLogo(String logoUrl) async {
    if (!_requireSeller()) return;

    await _runProfileOperation(
      operation: () => repo.updateStoreLogo(logoUrl.trim()),
      successState: (user) => StoreLogoUpdated(
        user: user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  Future<void> removeStoreLogo() async {
    if (!_requireSeller()) return;

    await _runProfileOperation(
      operation: repo.removeStoreLogo,
      successState: (user) => StoreLogoUpdated(
        user: user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  // ==========================================
  // EMAIL VERIFICATION
  // ==========================================

  Future<void> sendEmailVerification() async {
    if (!_canOperate()) return;

    _isBusy = true;

    _emitLoaded(isUpdating: true);

    try {
      final emailSent = await repo.sendEmailVerification();

      if (!emailSent) {
        _emailVerified = true;
      }

      if (isClosed) return;

      emit(
        ProfileVerificationSent(
          user: _user!,
          emailVerified: _emailVerified,
          hasPasswordProvider: _hasPasswordProvider,
          emailSent: emailSent,
        ),
      );
    } catch (e) {
      _emitError(e);
    } finally {
      _isBusy = false;
    }
  }

  Future<void> refreshEmailVerification() async {
    if (!_canOperate()) return;

    _isBusy = true;

    _emitLoaded(isUpdating: true);

    try {
      _emailVerified = await repo.isEmailVerified();

      _emitLoaded();
    } catch (e) {
      _emitError(e);
    } finally {
      _isBusy = false;
    }
  }

  // ==========================================
  // CHANGE PASSWORD
  // ==========================================

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (!_canOperate()) return;

    if (!_hasPasswordProvider) {
      _emitError(
        Exception('Your account does not use password authentication.'),
      );
      return;
    }

    if (currentPassword.isEmpty) {
      _emitError(Exception('Enter your current password.'));
      return;
    }

    if (newPassword.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(newPassword) ||
        !RegExp(r'[a-z]').hasMatch(newPassword) ||
        !RegExp(r'[0-9]').hasMatch(newPassword)) {
      _emitError(
        Exception(
          'Your password must contain at least 8 characters, '
          'an uppercase letter, a lowercase letter and a number.',
        ),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      _emitError(Exception('Passwords do not match.'));
      return;
    }

    if (currentPassword == newPassword) {
      _emitError(Exception('Choose a different password.'));
      return;
    }

    _isBusy = true;

    _emitLoaded(isUpdating: true);

    try {
      await repo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (isClosed) return;

      emit(
        ProfilePasswordChanged(
          user: _user!,
          emailVerified: _emailVerified,
          hasPasswordProvider: _hasPasswordProvider,
        ),
      );
    } catch (e) {
      _emitError(e);
    } finally {
      _isBusy = false;
    }
  }

  // ==========================================
  // COMMON OPERATION HANDLER
  // ==========================================

  Future<void> _runProfileOperation({
    required Future<UserModel> Function() operation,
    required ProfileState Function(UserModel) successState,
  }) async {
    if (!_canOperate()) return;

    _isBusy = true;

    _emitLoaded(isUpdating: true);

    try {
      final updatedUser = await operation();

      if (isClosed) return;

      _user = updatedUser;

      emit(successState(updatedUser));
    } catch (e) {
      _emitError(e);
    } finally {
      _isBusy = false;
    }
  }

  // ==========================================
  // STATE MANAGEMENT
  // ==========================================

  void _emitLoaded({bool isUpdating = false}) {
    if (isClosed || _user == null) return;

    emit(
      ProfileLoaded(
        user: _user!,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
        isUpdating: isUpdating,
      ),
    );
  }

  void clearError() {
    if (isClosed || _isBusy) return;

    if (_user == null) {
      emit(const ProfileInitial());
      return;
    }

    _emitLoaded();
  }

  void _emitError(Object error) {
    if (isClosed) return;

    emit(
      ProfileError(
        message: _getErrorMessage(error),
        user: _user,
        emailVerified: _emailVerified,
        hasPasswordProvider: _hasPasswordProvider,
      ),
    );
  }

  // ==========================================
  // ERROR MESSAGES
  // ==========================================

  String _getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-login-credentials':
          return 'Your current password is incorrect.';

        case 'weak-password':
          return 'Please choose a stronger password.';

        case 'network-request-failed':
          return 'Check your internet connection.';

        case 'too-many-requests':
          return 'Too many requests. Please try again later.';

        case 'user-not-found':
          return 'User account not found.';

        case 'user-disabled':
          return 'This account has been disabled.';

        case 'requires-recent-login':
          return 'Please sign in again to continue.';

        case 'user-mismatch':
          return 'Your account session has changed.';

        default:
          return error.message ?? 'An authentication error occurred.';
      }
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to perform this action.';

        case 'unavailable':
          return 'Service unavailable. Please try again.';

        case 'not-found':
          return 'Your profile could not be found.';

        default:
          return 'Unable to access your profile.';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}
