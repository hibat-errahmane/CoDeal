import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/auth/presentation/screens/reset_password_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String role;

  const ForgotPasswordScreen({super.key, this.role = 'Customer'});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  late String selectedRole;
  bool _hasError = false;

  static const lightGreen = Color(0xFFE6F1EB);
  static const errorColor = Color(0xFFC94E3E);
  static const disabledColor = Color(0xFFDCE3DD);

  @override
  void initState() {
    super.initState();
    selectedRole = widget.role;
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // Email validation
  bool _isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());
  }

  // Send reset link
  void _sendResetLink() {
    if (context.read<AuthCubit>().state is AuthLoading) return;
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();

    setState(() {
      _hasError = !_isValidEmail(email);
    });

    if (_hasError) return;

    context.read<AuthCubit>().resetPassword(email);
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
    } else if (state is AuthPasswordResetSent) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              ResetPasswordScreen(email: state.email, role: selectedRole),
        ),
      );
    }
  }

  // Change account role
  Future<void> _changeRole() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Choose your account type',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
                title: const Text('Customer'),
                trailing: selectedRole == 'Customer'
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(sheetContext, 'Customer'),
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
                onTap: () => Navigator.pop(sheetContext, 'Seller'),
              ),
            ],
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
      listenWhen: (previous, current) =>
          ModalRoute.of(context)?.isCurrent ?? false,
      listener: _handleAuthState,
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return PopScope(
          canPop: !isLoading,
          child: _buildPage(context, isLoading),
        );
      },
    );
  }

  Widget _buildPage(BuildContext context, bool isLoading) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 70,
        leading: IconButton(
          onPressed: isLoading ? null : () => Navigator.maybePop(context),
          icon: const Icon(
            Icons.arrow_back,
            size: 26,
            color: AppColors.textDark,
          ),
        ),
        title: const Text(
          'Forgot password',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account role banner
              _buildRoleBanner(isLoading),

              const SizedBox(height: 24),

              // Key icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.key_outlined,
                  size: 34,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 22),

              // Title
              const Text(
                'Let’s get you back in.',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Enter the email you use for CoDeal. '
                'We’ll help you reset your password.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textGrey,
                ),
              ),

              const SizedBox(height: 24),

              // Email label
              const Text(
                'Email',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 8),

              // Email input
              TextField(
                controller: _emailController,
                enabled: !isLoading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                onChanged: (value) {
                  setState(() {
                    _hasError = value.isNotEmpty && !_isValidEmail(value);
                  });
                },
                onSubmitted: (_) {
                  if (!_hasError) {
                    _sendResetLink();
                  }
                },
                style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                decoration: InputDecoration(
                  hintText: 'you@example.com',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textGrey,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _hasError ? errorColor : AppColors.border,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _hasError ? errorColor : AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              // Email validation message
              if (_hasError) ...[
                const SizedBox(height: 8),
                const Text(
                  'Error: Enter a valid email, '
                  'such as name@example.com.',
                  style: TextStyle(fontSize: 12, color: errorColor),
                ),
              ],

              const SizedBox(height: 22),

              // Send reset link button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (_hasError || isLoading) ? null : _sendResetLink,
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
                          'Send reset link',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 22),

              // Privacy information
              _buildPrivacyBanner(),

              const SizedBox(height: 24),

              // Back to sign in
              Center(
                child: TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.maybePop(context),
                  child: const Text(
                    'Back to sign in',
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
    );
  }

  // Account banner
  Widget _buildRoleBanner(bool isLoading) {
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
            onPressed: isLoading ? null : _changeRole,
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

  // Privacy banner
  Widget _buildPrivacyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 25,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hasError
                      ? 'Your account details stay private'
                      : 'Check your inbox',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _hasError
                      ? 'If an account exists for this '
                            'email, you’ll receive a reset link.'
                      : 'If an account exists for this '
                            'email, you’ll receive a reset link. '
                            'This helps keep your account '
                            'details private.',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
