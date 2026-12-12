import 'package:equatable/equatable.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final UserModel user;
  final bool emailVerified;
  final bool hasPasswordProvider;
  final bool isUpdating;

  const ProfileLoaded({
    required this.user,
    required this.emailVerified,
    this.hasPasswordProvider = false,
    this.isUpdating = false,
  });

  @override
  List<Object?> get props => [
    user,
    emailVerified,
    hasPasswordProvider,
    isUpdating,
  ];
}

class ProfileUpdated extends ProfileLoaded {
  const ProfileUpdated({
    required super.user,
    required super.emailVerified,
    required super.hasPasswordProvider,
  });
}

class ProfilePhotoUpdated extends ProfileLoaded {
  const ProfilePhotoUpdated({
    required super.user,
    required super.emailVerified,
    required super.hasPasswordProvider,
  });
}

class StoreLogoUpdated extends ProfileLoaded {
  const StoreLogoUpdated({
    required super.user,
    required super.emailVerified,
    required super.hasPasswordProvider,
  });
}

class ProfileVerificationSent extends ProfileLoaded {
  final bool emailSent;

  const ProfileVerificationSent({
    required super.user,
    required super.emailVerified,
    required super.hasPasswordProvider,
    required this.emailSent,
  });

  @override
  List<Object?> get props => [...super.props, emailSent];
}

class ProfilePasswordChanged extends ProfileLoaded {
  const ProfilePasswordChanged({
    required super.user,
    required super.emailVerified,
    required super.hasPasswordProvider,
  });
}

class ProfileError extends ProfileState {
  final String message;
  final UserModel? user;
  final bool emailVerified;
  final bool hasPasswordProvider;

  const ProfileError({
    required this.message,
    this.user,
    this.emailVerified = false,
    this.hasPasswordProvider = false,
  });

  @override
  List<Object?> get props => [
    message,
    user,
    emailVerified,
    hasPasswordProvider,
  ];
}
