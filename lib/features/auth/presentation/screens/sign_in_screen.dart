
import 'package:flutter/material.dart';

import 'package:codeal/features/auth/presentation/screens/auth_gate.dart';
import 'package:codeal/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:codeal/features/auth/presentation/screens/create_account_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/l10n/l10n.dart';

class SignInScreen extends StatefulWidget {
  final String role;

  const SignInScreen({super.key, this.role = 'Customer'});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late String selectedRole;

  bool _obscurePassword = true;
  bool _submitted = false;

  String? _emailError;
  String? _passwordError;

  static const Color lightGreen = Color(0xFFE6F1EB);
  static const Color errorColor = Color(0xFFC94E3E);
  static const Color errorBackground = Color(0xFFF9ECE8);

  bool get _hasErrors => _emailError != null || _passwordError != null;

  @override
  void initState() {
    super.initState();
    selectedRole = widget.role;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());
  }

  void _validateFields() {
    final l10n = context.l10n;
    setState(() {
      _emailError = _isValidEmail(_emailController.text)
          ? null
          : l10n.enterValidEmailExample;

      _passwordError = _passwordController.text.isEmpty
          ? l10n.passwordRequired
          : null;
    });
  }

  void _signIn() {
    FocusScope.of(context).unfocus();

    _submitted = true;
    _validateFields();

    if (_hasErrors) return;

    context.read<AuthCubit>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changeRole() async {
    final l10n = context.l10n;
    final String? result = await showModalBottomSheet<String>(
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
                Text(
                  l10n.chooseAccountType,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(
                    Icons.people_outline,
                    color: AppColors.primary,
                  ),
                  title: Text(l10n.customerRole),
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
                  title: Text(l10n.sellerRole),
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

  Future<void> _handleAuthState(BuildContext context, AuthState state) async {
    if (state is AuthError) {
      _showMessage(state.message);
    } else if (state is AuthSuccess) {
      _passwordController.clear();

      _goToHome();
    } else if (state is AuthProfileRequired) {
      final user = await Navigator.of(context).push<UserModel>(
        MaterialPageRoute<UserModel>(
          builder: (_) =>
              CompleteProfileScreen(profile: state.profile, role: selectedRole),
        ),
      );

      if (!mounted || user == null) return;

      _goToHome();
    }
  }

  void _goToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) {
        return ModalRoute.of(context)?.isCurrent ?? false;
      },
      listener: _handleAuthState,
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return PopScope(
          canPop: !isLoading,
          child: Scaffold(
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
              title: Text(
                l10n.signIn,
                style: const TextStyle(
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
                    Text(
                      l10n.welcomeBack,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.signInToKeepDealsGoing,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textGrey,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _buildRoleBanner(l10n),
                    if (_hasErrors) ...[
                      const SizedBox(height: 22),
                      _buildErrorBanner(l10n),
                    ],
                    const SizedBox(height: 22),
                    _buildLabel(l10n.email),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textDark,
                      ),
                      onChanged: (_) {
                        if (_submitted) {
                          _validateFields();
                        }
                      },
                      decoration: _inputDecoration(
                        hint: 'you@example.com',
                        hasError: _emailError != null,
                      ),
                    ),
                    if (_emailError != null) _buildFieldError(_emailError!),
                    const SizedBox(height: 20),
                    _buildLabel(l10n.passwordLabel),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.password],
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textDark,
                      ),
                      onSubmitted: (_) => _signIn(),
                      onChanged: (_) {
                        if (_submitted) {
                          _validateFields();
                        }
                      },
                      decoration: _inputDecoration(
                        hint: l10n.enterYourPassword,
                        hasError: _passwordError != null,
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? l10n.showPassword
                              : l10n.hidePassword,
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textGrey,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    if (_passwordError != null)
                      _buildFieldError(_passwordError!),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ForgotPasswordScreen(role: selectedRole),
                            ),
                          );
                        },
                        child: Text(
                          l10n.forgotPassword,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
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
                            : Text(
                                l10n.signIn,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    if (!_hasErrors) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Expanded(child: Divider(color: AppColors.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              l10n.orDivider,
                              style: const TextStyle(
                                color: AppColors.textGrey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider(color: AppColors.border)),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _buildGoogleButton(isLoading, l10n),
                    ],
                    const SizedBox(height: 22),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  CreateAccountScreen(role: selectedRole),
                            ),
                          );
                        },
                        child: Text(
                          l10n.newToCoDealSignUp,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    if (!_hasErrors) ...[
                      const SizedBox(height: 24),
                      _buildCommunityBanner(l10n),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleBanner(AppLocalizations l10n) {
    final roleLabel = selectedRole == 'Customer' ? l10n.customerAccount : l10n.sellerAccount;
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
              roleLabel,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _changeRole,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 30),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.change,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: errorBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 23, color: errorColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.checkYourDetails,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: errorColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.signInDetailsError,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: errorColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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

  InputDecoration _inputDecoration({
    required String hint,
    required bool hasError,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: AppColors.textGrey),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: hasError ? errorColor : AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hasError ? errorColor : AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildFieldError(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        message,
        style: const TextStyle(fontSize: 12, color: errorColor, height: 1.4),
      ),
    );
  }

  Widget _buildGoogleButton(bool isLoading, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () {
                context.read<AuthCubit>().signInWithGoogle();
              },
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textDark,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/google_logo.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
            ),
            Expanded(
              child: Text(
                l10n.continueWithGoogle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCommunityBanner(AppLocalizations l10n) {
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
            color: AppColors.primary,
            size: 25,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.yourAccountYourCommunity,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.signInCommunityBanner,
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
