import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import 'package:codeal/features/auth/presentation/screens/auth_gate.dart';
import 'package:codeal/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/l10n/l10n.dart';

class CreateAccountScreen extends StatefulWidget {
  final String role;

  const CreateAccountScreen({super.key, this.role = 'Customer'});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  static const Color primary = Color(0xFF145C46);
  static const Color background = Color(0xFFF8F9F5);
  static const Color textDark = Color(0xFF172D25);
  static const Color textGrey = Color(0xFF727D77);
  static const Color border = Color(0xFFDCE2DD);

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late String selectedRole;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _termsAccepted = false;

  bool _isNavigating = false;
  bool _openingGoogleProfile = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    selectedRole = widget.role.toLowerCase() == 'seller'
        ? 'Seller'
        : 'Customer';
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  // Password requirements displayed in the UI.

  bool get _hasMinLength => _passwordController.text.length >= 8;

  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_passwordController.text);

  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(_passwordController.text);

  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_passwordController.text);

  bool get _passwordsMatch =>
      _passwordController.text.isNotEmpty &&
      _passwordController.text == _confirmPasswordController.text;

  bool get _validEmail =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
          .hasMatch(_emailController.text.trim());

  bool get _validPhone =>
      RegExp(r'^[567]\d{8}$').hasMatch(_phoneController.text.trim());

  bool get _canRegister =>
      _fullNameController.text.trim().isNotEmpty &&
      _validEmail &&
      _validPhone &&
      _hasMinLength &&
      _hasUppercase &&
      _hasLowercase &&
      _hasNumber &&
      _passwordsMatch &&
      _termsAccepted;

  void _refreshForm(String value) {
    setState(() {
      _errorMessage = null;
    });
  }

  void _goToHome() {
    if (!mounted || _isNavigating) return;
    _isNavigating = true;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  // Send the registration request to AuthCubit.

  void _createAccount() {
    if (!_canRegister ||
        _isNavigating ||
        _openingGoogleProfile ||
        context.read<AuthCubit>().state is AuthLoading)
      return;
    FocusScope.of(context).unfocus();

    context.read<AuthCubit>().register(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: '+213${_phoneController.text.trim()}',
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      role: selectedRole,
      termsAccepted: _termsAccepted,
    );
  }

  // Listen to authentication states.

  Future<void> _handleAuthState(BuildContext context, AuthState state) async {
    if (!mounted || _isNavigating || _openingGoogleProfile) return;

    if (state is AuthError) {
      setState(() => _errorMessage = state.message);
    } else if (state is AuthSuccess) {
      _showCompletedProfile();
    } else if (state is AuthProfileRequired) {
      _openingGoogleProfile = true;
      try {
        final user = await Navigator.of(context).push<UserModel>(
          MaterialPageRoute<UserModel>(
            builder: (_) => CompleteProfileScreen(
              profile: state.profile,
              role: selectedRole,
            ),
          ),
        );
        if (!mounted || user == null) return;
        _showCompletedProfile();
      } finally {
        _openingGoogleProfile = false;
      }
    }
  }

  void _showCompletedProfile() {
    _passwordController.clear();
    _confirmPasswordController.clear();
    _goToHome();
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
          canPop: !isLoading,
          child: Scaffold(
            backgroundColor: background,

            appBar: AppBar(
              backgroundColor: background,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: !isLoading,
              iconTheme: const IconThemeData(color: textDark),
            ),

            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: AbsorbPointer(
                      absorbing: isLoading,
                      child: _buildForm(isLoading),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildForm(bool isLoading) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.createAccountHeading,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          l10n.createAccountSupportingText,
          style: TextStyle(fontSize: 15, color: textGrey),
        ),

        const SizedBox(height: 24),

        _buildGoogleButton(isLoading),

        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(child: Divider(color: border)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(l10n.orDivider, style: TextStyle(color: textGrey)),
            ),
            Expanded(child: Divider(color: border)),
          ],
        ),

        const SizedBox(height: 18),

        _buildRoleSelector(),

        const SizedBox(height: 24),

        if (_errorMessage != null) ...[
          _buildErrorBanner(),
          const SizedBox(height: 16),
        ],

        _buildLabel(l10n.fullNameLabel),

        _buildTextField(
          controller: _fullNameController,
          hint: l10n.fullNameHint,
          icon: Icons.person_outline,
          keyboardType: TextInputType.name,
        ),

        const SizedBox(height: 18),

        _buildLabel(l10n.emailLabel),

        _buildTextField(
          controller: _emailController,
          hint: l10n.emailAddressHint,
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          hasError: _emailController.text.isNotEmpty && !_validEmail,
        ),

        if (_emailController.text.isNotEmpty && !_validEmail)
          _buildFieldError(l10n.invalidEmailAddressError),

        const SizedBox(height: 18),

        _buildLabel(l10n.phoneNumber),

        _buildPhoneField(),

        if (_phoneController.text.isNotEmpty && !_validPhone)
          _buildFieldError(l10n.phoneNumberValidationError),

        const SizedBox(height: 18),

        _buildLabel(l10n.passwordLabel),

        _buildTextField(
          controller: _passwordController,
          hint: l10n.createPasswordHint,
          icon: Icons.lock_outline,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: textGrey,
            ),
          ),
        ),

        const SizedBox(height: 12),

        _buildPasswordRequirement(
          l10n.passwordMinLengthRequirement,
          _hasMinLength,
        ),

        _buildPasswordRequirement(
          l10n.passwordUppercaseRequirement,
          _hasUppercase,
        ),

        _buildPasswordRequirement(
          l10n.passwordLowercaseRequirement,
          _hasLowercase,
        ),

        _buildPasswordRequirement(l10n.passwordNumberRequirement, _hasNumber),

        const SizedBox(height: 18),

        _buildLabel(l10n.confirmPasswordLabel),

        _buildTextField(
          controller: _confirmPasswordController,
          hint: l10n.confirmPasswordHint,
          icon: Icons.lock_outline,
          obscureText: _obscureConfirmPassword,
          hasError:
              _confirmPasswordController.text.isNotEmpty && !_passwordsMatch,
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _obscureConfirmPassword = !_obscureConfirmPassword;
              });
            },
            icon: Icon(
              _obscureConfirmPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: textGrey,
            ),
          ),
        ),

        if (_confirmPasswordController.text.isNotEmpty && !_passwordsMatch)
          _buildFieldError(l10n.passwordMismatchError),

        const SizedBox(height: 20),

        _buildTermsCheckbox(),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _canRegister && !isLoading ? _createAccount : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFD7E1D9),
              disabledForegroundColor: const Color(0xFF8B9A90),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 23,
                    width: 23,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primary,
                    ),
                  )
                : Text(
                    l10n.createAccount,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),

        const SizedBox(height: 20),

        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.alreadyHaveAccount, style: TextStyle(color: textGrey)),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  l10n.signIn,
                  style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGoogleButton(bool isLoading) {
    final l10n = context.l10n;
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () {
                FocusScope.of(context).unfocus();

                context.read<AuthCubit>().signInWithGoogle();
              },
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: textDark,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          children: [
            Image.asset('assets/images/google_logo.png', width: 20, height: 20),
            Expanded(
              child: Text(
                l10n.continueWithGoogle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSelector() {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0EB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildRoleOption(
              'Customer',
              l10n.customerRole,
              Icons.shopping_bag_outlined,
            ),
          ),
          Expanded(
            child: _buildRoleOption(
              'Seller',
              l10n.sellerRole,
              Icons.storefront_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleOption(String role, String label, IconData icon) {
    final isSelected = selectedRole == role;

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: () {
        setState(() {
          selectedRole = role;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: isSelected ? Colors.white : textGrey),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : textGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    bool hasError = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: _refreshForm,
      style: const TextStyle(color: textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: textGrey, fontSize: 14),
        prefixIcon: Icon(icon, color: textGrey),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hasError ? Colors.red : border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: hasError ? Colors.red : primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    final l10n = context.l10n;
    final hasError = _phoneController.text.isNotEmpty && !_validPhone;

    return TextField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      onChanged: _refreshForm,

      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],

      decoration: InputDecoration(
        hintText: l10n.phoneNumberHint,
        hintStyle: const TextStyle(color: textGrey, fontSize: 14),

        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🇩🇿', style: TextStyle(fontSize: 20)),
              SizedBox(width: 8),
              Text(
                '+213',
                style: TextStyle(color: textDark, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 10),
              SizedBox(
                height: 24,
                child: VerticalDivider(width: 1, color: border),
              ),
            ],
          ),
        ),

        filled: true,
        fillColor: Colors.white,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hasError ? Colors.red : border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: hasError ? Colors.red : primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordRequirement(String text, bool satisfied) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(
            satisfied ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 17,
            color: satisfied ? primary : textGrey,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: satisfied ? primary : textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldError(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: const TextStyle(color: Colors.red, fontSize: 12),
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _termsAccepted,
          activeColor: primary,
          onChanged: (value) {
            setState(() {
              _termsAccepted = value ?? false;
            });
          },
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text.rich(
              TextSpan(
                text: l10n.agreeToTermsPrefix,
                style: TextStyle(color: textGrey, fontSize: 13),
                children: [
                  TextSpan(
                    text: l10n.termsOfService,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: l10n.andSeparator),
                  TextSpan(
                    text: l10n.privacyPolicy,
                    style: TextStyle(
                      color: primary,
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

  Widget _buildErrorBanner() {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF2B8B8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.authError(_errorMessage ?? ''),
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
