import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/profile/logic/profile_cubit.dart';
import 'package:codeal/features/profile/logic/profile_state.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/core/widgets/location_selector.dart';
import 'package:codeal/l10n/l10n.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit()..loadProfile(),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  UserModel? _user;

  String? _selectedWilaya;
  String? _selectedCommune;

  bool _isInitialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Initialize the form using Firestore data.
  void _initializeForm(UserModel user) {
    if (_isInitialized) return;

    _user = user;

    _nameController.text = user.fullName;

    final phone = user.phoneNumber.trim();

    _phoneController.text = phone.startsWith('+213')
        ? phone.substring(4)
        : phone;

    _selectedWilaya = user.wilaya;
    _selectedCommune = user.commune;

    _isInitialized = true;
  }

  // Save profile information.
  void _saveProfile() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final hasWilaya = _selectedWilaya?.isNotEmpty ?? false;

    final hasCommune = _selectedCommune?.isNotEmpty ?? false;

    if (hasWilaya != hasCommune) {
      _showMessage('Please select both wilaya and commune.');
      return;
    }

    final phone = _phoneController.text.replaceAll(RegExp(r'\s+'), '');

    context.read<ProfileCubit>().updateProfile(
      fullName: _nameController.text.trim(),

      phoneNumber: phone.isEmpty ? '' : '+213$phone',

      wilaya: _selectedWilaya ?? '',
      commune: _selectedCommune ?? '',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _decoration({
    required String hint,
    Widget? prefix,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: prefix,
      suffixIcon: suffix,

      filled: true,
      fillColor: Colors.white,

      hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 14),

      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Text(
        text,

        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.profileSavedSuccess),
              backgroundColor: AppColors.primary,
            ),
          );

          Navigator.pop(context, state.user);
        } else if (state is ProfileError) {
          _showMessage(state.message);
        }
      },

      builder: (context, state) {
        final isUpdating = state is ProfileLoaded && state.isUpdating;

        if (state is ProfileLoaded) {
          _initializeForm(state.user);
        }

        if (state is ProfileError && state.user != null) {
          _initializeForm(state.user!);
        }

        return PopScope(
          canPop: !isUpdating,

          child: Scaffold(
            backgroundColor: AppColors.background,

            appBar: AppBar(
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,

              title: Text(
                context.l10n.editProfile,

                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            body: _buildBody(state, isUpdating),
          ),
        );
      },
    );
  }

  Widget _buildBody(ProfileState state, bool isUpdating) {
    if (state is ProfileInitial || state is ProfileLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final user = _user;

    if (user == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Text(context.l10n.profileLoadError),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: () {
                context.read<ProfileCubit>().loadProfile();
              },

              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),

            child: AbsorbPointer(
              absorbing: isUpdating,

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      user.isSeller ? 'SELLER ACCOUNT' : 'CUSTOMER ACCOUNT',

                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Center(
                      child: CircleAvatar(
                        radius: 42,
                        backgroundColor: Color(0xFFE6F1EB),

                        child: Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                          size: 45,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // FULL NAME
                    _label('Full name'),

                    TextFormField(
                      controller: _nameController,

                      textCapitalization: TextCapitalization.words,

                      decoration: _decoration(hint: 'Enter your full name'),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Full name is required.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // EMAIL
                    _label('Email address'),

                    TextFormField(
                      initialValue: user.email,
                      readOnly: true,

                      decoration: _decoration(
                        hint: 'Email address',

                        suffix: const Icon(
                          Icons.lock_outline,
                          size: 18,
                          color: AppColors.textGrey,
                        ),
                      ).copyWith(fillColor: const Color(0xFFE9EDE9)),
                    ),

                    const SizedBox(height: 18),

                    // PHONE
                    _label(
                      user.isCustomer
                          ? 'Phone number (optional)'
                          : 'Phone number',
                    ),

                    TextFormField(
                      controller: _phoneController,

                      keyboardType: TextInputType.phone,

                      decoration: _decoration(
                        hint: '555 123 456',

                        prefix: const Padding(
                          padding: EdgeInsets.all(14),

                          child: Text(
                            '+213',

                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),

                      validator: (value) {
                        final phone = (value ?? '').replaceAll(
                          RegExp(r'\s+'),
                          '',
                        );

                        if (phone.isEmpty && user.isCustomer) {
                          return null;
                        }

                        if (!RegExp(r'^[567]\d{8}$').hasMatch(phone)) {
                          return 'Enter a valid '
                              'Algerian phone number.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    const Divider(color: AppColors.border),

                    const SizedBox(height: 16),

                    // LOCATION
                    Text(
                      context.l10n.yourLocation,

                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 16),

                    LocationSelector(
                      wilaya: _selectedWilaya,
                      commune: _selectedCommune,

                      enabled: !isUpdating,

                      onChanged: (wilaya, commune) {
                        setState(() {
                          _selectedWilaya = wilaya;
                          _selectedCommune = commune;
                        });
                      },
                    ),

                    const SizedBox(height: 30),

                    // SAVE CHANGES
                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: ElevatedButton(
                        onPressed: isUpdating ? null : _saveProfile,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,

                          foregroundColor: Colors.white,
                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        child: isUpdating
                            ? const SizedBox(
                                width: 22,
                                height: 22,

                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                context.l10n.saveChanges,

                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // CANCEL
                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: OutlinedButton(
                        onPressed: isUpdating
                            ? null
                            : () {
                                Navigator.pop(context);
                              },

                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textDark,

                          side: const BorderSide(color: AppColors.border),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        child: Text(context.l10n.cancel),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
