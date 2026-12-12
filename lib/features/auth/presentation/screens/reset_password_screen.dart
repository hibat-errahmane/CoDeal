import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/l10n/l10n.dart';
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

  void _resendResetLink() {
    context.read<AuthCubit>().resetPassword(widget.email.trim());
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthPasswordResetSent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'If an account exists for this email, '
            'you will receive a new reset link.',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    }

    if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message), backgroundColor: Colors.red),
      );
    }
  }

  void _backToSignIn() {
    int poppedRoutes = 0;

    Navigator.of(context).popUntil((route) {
      return poppedRoutes++ == 2 || route.isFirst;
    });
  }

  void _useDifferentEmail() {
    Navigator.maybePop(context);
  }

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

              Text(
                context.l10n.chooseAccountType,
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
                title: Text(context.l10n.customerRole),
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
                title: Text(context.l10n.sellerRole),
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
                context.l10n.resetPasswordPageTitle,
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
                    _buildRoleBanner(isLoading),

                    const SizedBox(height: 44),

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

                    Text(
                      context.l10n.checkYourDetails,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'If an account exists for this email, '
                      'you’ll receive a reset link.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.textGrey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      widget.email,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 32),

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

                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Haven’t received it?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            'Check your spam folder or try '
                            'resending. You can also go back '
                            'and check the email you entered.',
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
                                context.l10n.sendResetLinkAction,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 22),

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
                          context.l10n.backToSignIn,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: TextButton(
                        onPressed: isLoading ? null : _useDifferentEmail,

                        child: Text(
                          context.l10n.change,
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
              selectedRole == 'Customer' ? l10n.customerAccount : l10n.sellerAccount,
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
              l10n.change,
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
