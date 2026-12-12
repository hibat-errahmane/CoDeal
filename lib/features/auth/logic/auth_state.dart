import 'package:equatable/equatable.dart';

import 'package:codeal/features/auth/data/models/google_profile_model.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  final UserModel user;

  const AuthSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthPasswordResetSent extends AuthState {
  final String email;

  const AuthPasswordResetSent(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthVerificationSent extends AuthState {
  final String email;

  const AuthVerificationSent(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

class AuthProfileRequired extends AuthState {
  final GoogleProfileModel profile;

  const AuthProfileRequired(this.profile);

  @override
  List<Object?> get props => [profile];
}
