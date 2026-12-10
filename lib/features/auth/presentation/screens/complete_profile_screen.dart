import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/auth/data/models/google_profile_model.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';

class CompleteProfileScreen extends StatefulWidget {
  final GoogleProfileModel profile;
  final String role;

  const CompleteProfileScreen({
    super.key,
    required this.profile,
    this.role = 'Customer',
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  late final TextEditingController _fullNameController;

  final _phoneController = TextEditingController();

  late String selectedRole;

  bool _termsAccepted = false;
  String? _errorMessage;

  static const lightGreen = Color(0xFFE6F1EB);
  static const errorColor = Color(0xFFC94E3E);
  static const disabledColor = Color(0xFFDCE3DD);

  @override
  void initState() {
    super.initState();

    _fullNameController = TextEditingController(text: widget.profile.fullName);

    selectedRole = widget.role.toLowerCase() == 'seller'
        ? 'Seller'
        : 'Customer';
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  // Phone number validation

  bool get _validPhone {
    return RegExp(r'^[567]\d{8}$').hasMatch(_phoneController.text.trim());
  }

  // Check if the form is complete

  bool get _canSubmit =>
      _fullNameController.text.trim().isNotEmpty &&
      _validPhone &&
      _termsAccepted;

  void _refreshForm(String value) {
    setState(() {
      _errorMessage = null;
    });
  }

  // Complete the Google user profile

  void _completeProfile() {
    if (!_canSubmit) return;

    FocusScope.of(context).unfocus();

    context.read<AuthCubit>().completeGoogleProfile(
      fullName: _fullNameController.text.trim(),
      phoneNumber: '+213${_phoneController.text.trim()}',
      role: selectedRole,
      termsAccepted: _termsAccepted,
    );
  }

  // Cancel registration and sign out

  void _cancelRegistration() {
    context.read<AuthCubit>().signOut();
  }

  // Handle authentication states

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthError) {
      setState(() {
        _errorMessage = state.message;
      });
    }

    if (state is AuthSuccess) {
      Navigator.of(context).pop(state.user);
    }

    if (state is AuthSignedOut) {
      Navigator.of(context).pop();
    }
  }

  // Change account type

  Future<void> _changeRole() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Choose your account type',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 16),

                ListTile(
                  leading: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),

                  title: const Text('Customer'),

                  trailing: selectedRole == 'Customer'
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,

                  onTap: () {
                    Navigator.pop(sheetContext, 'Customer');
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.primary,
                  ),

                  title: const Text('Seller'),

                  trailing: selectedRole == 'Seller'
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,

                  onTap: () {
                    Navigator.pop(sheetContext, 'Seller');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      selectedRole = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) {
        return ModalRoute.of(context)?.isCurrent ?? false;
      },

      listener: _handleAuthState,

      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return PopScope(
          canPop: false,

          child: Scaffold(
            backgroundColor: AppColors.background,

            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              toolbarHeight: 70,

              leading: IconButton(
                onPressed: isLoading ? null : _cancelRegistration,

                icon: const Icon(
                  Icons.arrow_back,
                  size: 26,
                  color: AppColors.textDark,
                ),
              ),

              title: const Text(
                'Complete profile',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ),

            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),

                child: AbsorbPointer(
                  absorbing: isLoading,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      _buildGoogleProfile(),

                      const SizedBox(height: 28),

                      const Text(
                        'Almost there.',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Complete your profile to start '
                        'enjoying better deals together.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.textGrey,
                        ),
                      ),

                      const SizedBox(height: 22),

                      _buildRoleBanner(),

                      const SizedBox(height: 24),

                      if (_errorMessage != null) ...[
                        _buildErrorBanner(),
                        const SizedBox(height: 18),
                      ],

                      // Full name
                      _buildLabel('Full name'),

                      const SizedBox(height: 8),

                      TextField(
                        controller: _fullNameController,
                        onChanged: _refreshForm,

                        keyboardType: TextInputType.name,

                        decoration: _inputDecoration(
                          hint: 'Enter your full name',
                          icon: Icons.person_outline,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Google email: read-only
                      _buildLabel('Email'),

                      const SizedBox(height: 8),

                      InputDecorator(
                        decoration: _inputDecoration(
                          hint: '',
                          icon: Icons.email_outlined,
                          suffixIcon: const Icon(
                            Icons.lock_outline,
                            color: AppColors.textGrey,
                            size: 20,
                          ),
                          readOnly: true,
                        ),

                        child: Text(
                          widget.profile.email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Phone number
                      _buildLabel('Phone number'),

                      const SizedBox(height: 8),

                      _buildPhoneField(),

                      if (_phoneController.text.isNotEmpty && !_validPhone) ...[
                        const SizedBox(height: 8),

                        const Text(
                          'Enter 9 digits starting '
                          'with 5, 6 or 7.',
                          style: TextStyle(fontSize: 12, color: errorColor),
                        ),
                      ],

                      const SizedBox(height: 24),

                      _buildTermsCheckbox(),

                      const SizedBox(height: 24),

                      // Complete profile button
                      SizedBox(
                        width: double.infinity,
                        height: 50,

                        child: ElevatedButton(
                          onPressed: _canSubmit && !isLoading
                              ? _completeProfile
                              : null,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,

                            foregroundColor: Colors.white,

                            disabledBackgroundColor: disabledColor,

                            disabledForegroundColor: AppColors.textGrey,

                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),

                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,

                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                )
                              : const Text(
                                  'Complete profile',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Cancel registration
                      Center(
                        child: TextButton(
                          onPressed: isLoading ? null : _cancelRegistration,

                          child: const Text(
                            'Cancel and sign out',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Google profile picture

  Widget _buildGoogleProfile() {
    final photoUrl = widget.profile.photoUrl;

    return Center(
      child: Column(
        children: [
          ClipOval(
            child: SizedBox(
              width: 82,
              height: 82,

              child: photoUrl != null && photoUrl.isNotEmpty
                  ? Image.network(
                      photoUrl,
                      fit: BoxFit.cover,

                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultAvatar();
                      },
                    )
                  : _buildDefaultAvatar(),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Image.asset(
                'assets/images/google_logo.png',
                width: 18,
                height: 18,

                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.account_circle_outlined,
                    size: 18,
                    color: AppColors.primary,
                  );
                },
              ),

              const SizedBox(width: 8),

              const Text(
                'Connected with Google',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: lightGreen,

      child: const Icon(
        Icons.person_outline,
        size: 45,
        color: AppColors.primary,
      ),
    );
  }

  // Account role banner

  Widget _buildRoleBanner() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),

      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Icon(
            selectedRole == 'Customer'
                ? Icons.person_outline
                : Icons.storefront_outlined,

            color: AppColors.primary,
            size: 24,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              '$selectedRole account',

              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          TextButton(
            onPressed: _changeRole,

            child: const Text(
              'Change',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Field label

  Widget _buildLabel(String label) {
    return Text(
      label,

      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }

  // Common input decoration

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
    Widget? suffixIcon,
    bool readOnly = false,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(fontSize: 14, color: AppColors.textGrey),

      prefixIcon: icon == null ? null : Icon(icon, color: AppColors.textGrey),

      suffixIcon: suffixIcon,

      filled: true,

      fillColor: readOnly ? const Color(0xFFEEF0ED) : Colors.white,

      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),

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

  // Algerian phone number field

  Widget _buildPhoneField() {
    return TextField(
      controller: _phoneController,

      keyboardType: TextInputType.phone,

      onChanged: _refreshForm,

      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],

      decoration: _inputDecoration(hint: '555 123 456').copyWith(
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),

          child: Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              Text('🇩🇿', style: TextStyle(fontSize: 20)),

              SizedBox(width: 8),

              Text(
                '+213',

                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(width: 10),

              SizedBox(
                height: 24,

                child: VerticalDivider(width: 1, color: AppColors.border),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Terms acceptance

  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Checkbox(
          value: _termsAccepted,

          activeColor: AppColors.primary,

          onChanged: (value) {
            setState(() {
              _termsAccepted = value ?? false;
              _errorMessage = null;
            });
          },
        ),

        const Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 12),

            child: Text.rich(
              TextSpan(
                text: 'I agree to the ',

                style: TextStyle(color: AppColors.textGrey, fontSize: 13),

                children: [
                  TextSpan(
                    text: 'Terms of Service',

                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  TextSpan(text: ' and '),

                  TextSpan(
                    text: 'Privacy Policy.',

                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Firebase error banner

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFF9ECE8),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          const Icon(Icons.error_outline, color: errorColor),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              _errorMessage ?? '',

              style: const TextStyle(fontSize: 13, color: errorColor),
            ),
          ),
        ],
      ),
    );
  }
}
