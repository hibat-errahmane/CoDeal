import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:codeal/features/auth/data/repositories/auth_repo_abstract.dart';
import 'package:codeal/features/auth/data/repositories/auth_repository.dart';

import 'package:codeal/features/auth/logic/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AbstractAuthRepo repo;

  AuthCubit({AbstractAuthRepo? repository})
    : repo = repository ?? AuthRepository.getInstance(),
      super(const AuthInitial());

  // ==========================================
  // 1. CREATE ACCOUNT
  // ==========================================

  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required String role,
    required bool termsAccepted,
  }) async {
    if (state is AuthLoading) return;

    final validationError = _validateRegistration(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      confirmPassword: confirmPassword,
      role: role,
      termsAccepted: termsAccepted,
    );

    if (validationError != null) {
      emit(AuthError(validationError));
      return;
    }

    emit(const AuthLoading());

    try {
      final user = await repo.register(
        fullName: fullName.trim(),
        email: email.trim(),
        phoneNumber: phoneNumber.trim(),
        password: password,
        role: role.toLowerCase().trim(),
        termsAccepted: termsAccepted,
      );

      if (!isClosed) {
        emit(AuthSuccess(user));
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 2. SIGN IN
  // ==========================================

  Future<void> signIn({required String email, required String password}) async {
    if (state is AuthLoading) return;

    if (!_isValidEmail(email)) {
      emit(const AuthError('Enter a valid email address.'));
      return;
    }

    if (password.isEmpty) {
      emit(const AuthError('Please enter your password.'));
      return;
    }

    emit(const AuthLoading());

    try {
      final user = await repo.signIn(email: email.trim(), password: password);

      if (!isClosed) {
        emit(AuthSuccess(user));
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 3. GOOGLE SIGN IN
  // ==========================================

  Future<void> signInWithGoogle() async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final user = await repo.signInWithGoogle();

      if (!isClosed) {
        emit(AuthSuccess(user));
      }
    } on GoogleProfileRequiredException catch (e) {
      if (!isClosed) {
        emit(AuthProfileRequired(e.profile));
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // COMPLETE GOOGLE PROFILE
  // ==========================================

  Future<void> completeGoogleProfile({
    required String fullName,
    required String phoneNumber,
    required String role,
    required bool termsAccepted,
  }) async {
    if (state is AuthLoading) return;

    if (fullName.trim().isEmpty) {
      emit(const AuthError('Please enter your full name.'));
      return;
    }

    if (!RegExp(r'^\+213[567]\d{8}$').hasMatch(phoneNumber.trim())) {
      emit(const AuthError('Enter a valid Algerian phone number.'));
      return;
    }

    if (!['customer', 'seller'].contains(role.trim().toLowerCase())) {
      emit(const AuthError('Please select a valid account type.'));
      return;
    }

    if (!termsAccepted) {
      emit(const AuthError('You must accept the terms and privacy policy.'));
      return;
    }

    emit(const AuthLoading());

    try {
      final user = await repo.completeGoogleProfile(
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        role: role.trim().toLowerCase(),
        termsAccepted: termsAccepted,
      );

      if (!isClosed) {
        emit(AuthSuccess(user));
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 4. FORGOT PASSWORD
  // ==========================================

  Future<void> resetPassword(String email) async {
    if (state is AuthLoading) return;

    if (!_isValidEmail(email)) {
      emit(const AuthError('Enter a valid email address.'));
      return;
    }

    emit(const AuthLoading());

    try {
      await repo.resetPassword(email.trim());

      if (!isClosed) {
        emit(AuthPasswordResetSent(email.trim()));
      }
    } on FirebaseAuthException catch (e) {
      // Avoid revealing whether an email is registered.
      if (e.code == 'user-not-found') {
        if (!isClosed) {
          emit(AuthPasswordResetSent(email.trim()));
        }
      } else {
        _emitError(e);
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 5. CHECK CURRENT USER
  // ==========================================

  Future<void> checkCurrentUser() async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final user = await repo.getCurrentUser();

      if (isClosed) return;

      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(const AuthSignedOut());
      }
    } on GoogleProfileRequiredException catch (e) {
      if (!isClosed) {
        emit(AuthProfileRequired(e.profile));
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 6. EMAIL VERIFICATION
  // ==========================================

  Future<void> sendEmailVerification() async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final user = await repo.getCurrentUser();

      if (user == null) {
        throw Exception('No authenticated user.');
      }

      await repo.sendEmailVerification();

      if (!isClosed) {
        emit(AuthVerificationSent(user.email));
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 7. SIGN OUT
  // ==========================================

  Future<void> signOut() async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      await repo.signOut();

      if (!isClosed) {
        emit(const AuthSignedOut());
      }
    } catch (e) {
      _emitError(e);
    }
  }

  // ==========================================
  // 8. REGISTRATION VALIDATION
  // ==========================================

  String? _validateRegistration({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required String role,
    required bool termsAccepted,
  }) {
    if (fullName.trim().isEmpty) {
      return 'Please enter your full name.';
    }

    if (!_isValidEmail(email)) {
      return 'Enter a valid email address.';
    }

    if (!RegExp(r'^\+213[567]\d{8}$').hasMatch(phoneNumber.trim())) {
      return 'Enter a valid Algerian phone number.';
    }

    if (password.length < 8) {
      return 'Password must contain at least 8 characters.';
    }

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Password must contain an uppercase letter.';
    }

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Password must contain a lowercase letter.';
    }

    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Password must contain a number.';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }

    if (!['customer', 'seller'].contains(role.trim().toLowerCase())) {
      return 'Please select a valid account type.';
    }

    if (!termsAccepted) {
      return 'You must accept the terms and privacy policy.';
    }

    return null;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());
  }

  // ==========================================
  // 9. ERROR HANDLING
  // ==========================================

  void _emitError(Object error) {
    if (isClosed) return;

    emit(AuthError(_getErrorMessage(error)));
  }

  String _getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'An account already exists with this email.';

        case 'invalid-email':
          return 'Invalid email address.';

        case 'weak-password':
          return 'Your password is too weak.';

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Invalid email or password.';

        case 'user-disabled':
          return 'This account has been disabled.';

        case 'network-request-failed':
          return 'Check your internet connection.';

        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';

        case 'operation-not-allowed':
          return 'This authentication method is not enabled.';

        default:
          return 'Authentication failed. Please try again.';
      }
    }

    if (error is UnimplementedError) {
      return 'Google authentication is coming soon.';
    }

    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'You do not have permission to access this data.';
    }

    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }

    return 'An unexpected error occurred.';
  }
}
