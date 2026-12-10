import 'package:equatable/equatable.dart';

import 'package:codeal/features/auth/data/models/google_profile_model.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Initial state.
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Authentication operation in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

// Registration or login completed successfully.
class AuthSuccess extends AuthState {
  final UserModel user;

  const AuthSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

// Authentication operation failed.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Password reset request completed.
class AuthPasswordResetSent extends AuthState {
  final String email;

  const AuthPasswordResetSent(this.email);

  @override
  List<Object?> get props => [email];
}

// Email verification link sent.
class AuthVerificationSent extends AuthState {
  final String email;

  const AuthVerificationSent(this.email);

  @override
  List<Object?> get props => [email];
}

// User signed out.
class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

// Google authentication succeeded,
// but the user needs to complete their profile.

class AuthProfileRequired extends AuthState {
  final GoogleProfileModel profile;

  const AuthProfileRequired(this.profile);

  @override
  List<Object?> get props => [profile];
}
