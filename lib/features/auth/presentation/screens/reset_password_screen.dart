import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/l10n/l10n.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String role;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    this.role = 'Customer',
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late String selectedRole;

  static const lightGreen = Color(0xFFE6F1EB);

  @override
  void initState() {
    super.initState();
    selectedRole = widget.role;
  }

  // Resend reset link using Firebase
  void _resendResetLink() {
    context.read<AuthCubit>().resetPassword(widget.email.trim());
  }

  // Handle authentication states
  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthPasswordResetSent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.resetLinkSentMessage),
          backgroundColor: AppColors.primary,
        ),
      );
    }

    if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.authError(state.message)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Return to the sign-in screen
  void _backToSignIn() {
    int poppedRoutes = 0;

    Navigator.of(context).popUntil((route) {
      return poppedRoutes++ == 2 || route.isFirst;
    });
  }

  // Return to the email input screen
  void _useDifferentEmail() {
    Navigator.maybePop(context);
  }

  // Change account role
  Future<void> _changeRole() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),

              Text(
                l10n.chooseAccountType,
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
                title: Text(l10n.customerRole),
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
                title: Text(l10n.sellerRole),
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
      listenWhen: (previous, current) {
        return ModalRoute.of(context)?.isCurrent ?? false;
      },

      listener: _handleAuthState,

      builder: (context, state) {
        final l10n = context.l10n;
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
                l10n.resetPasswordTitle,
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
                    // Account role
                    _buildRoleBanner(isLoading),

                    const SizedBox(height: 44),

                    // Email confirmation illustration
                    Center(
                      child: Container(
                        width: 86,
                        height: 86,

                        decoration: const BoxDecoration(
                          color: lightGreen,
                          shape: BoxShape.circle,
                        ),

                        child: const Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.mail_outline,
                              size: 42,
                              color: AppColors.primary,
                            ),

                            Positioned(
                              right: 14,
                              bottom: 14,

                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: lightGreen,

                                child: Icon(
                                  Icons.check,
                                  size: 22,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Main title
                    Text(
                      l10n.checkInboxTitle,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      l10n.resetPrivacyMessage,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.textGrey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Display the entered email
                    Text(
                      widget.email,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Help card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(16),

                        border: Border.all(color: AppColors.border),

                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            l10n.checkSpamTitle,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            l10n.checkSpamDescription,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Resend reset link
                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: OutlinedButton(
                        onPressed: isLoading ? null : _resendResetLink,

                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,

                          side: const BorderSide(color: AppColors.border),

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
                                l10n.resendResetLink,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Back to sign in button
                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton(
                        onPressed: isLoading ? null : _backToSignIn,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        child: Text(
                          l10n.backToSignIn,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Use a different email
                    Center(
                      child: TextButton(
                        onPressed: isLoading ? null : _useDifferentEmail,

                        child: Text(
                          l10n.useDifferentEmail,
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
        );
      },
    );
  }

  // Account role banner
  Widget _buildRoleBanner(bool isLoading) {
    final l10n = context.l10n;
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

            size: 24,
            color: AppColors.primary,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              l10n.accountRoleLabel(
                selectedRole == 'Customer'
                    ? l10n.customerRole
                    : l10n.sellerRole,
              ),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),

          TextButton(
            onPressed: isLoading ? null : _changeRole,

            child: Text(
              l10n.changeRole,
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
}
