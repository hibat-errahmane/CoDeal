import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/l10n/l10n.dart';

class AuthenticatedScreen extends StatelessWidget {
  final UserModel user;

  const AuthenticatedScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSeller = user.role.toLowerCase() == 'seller';

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },

      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.background,

          appBar: AppBar(
            backgroundColor: Colors.white,
            automaticallyImplyLeading: false,

            title: Text(
              l10n.appTitle,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),

            actions: [
              IconButton(
                tooltip: l10n.signOut,
                onPressed: isLoading
                    ? null
                    : () {
                        context.read<AuthCubit>().signOut();
                      },
                icon: const Icon(Icons.logout, color: AppColors.primary),
              ),
            ],
          ),

          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: const Color(0xFFE6F1EB),
                    child: Icon(
                      isSeller
                          ? Icons.storefront_outlined
                          : Icons.person_outline,
                      size: 45,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    l10n.authenticatedWelcome(user.fullName),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    user.email,
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F1EB),
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Text(
                      isSeller ? l10n.sellerAccount : l10n.buyerAccount,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    l10n.authenticatedSuccessMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textGrey),
                  ),

                  if (isLoading) ...[
                    const SizedBox(height: 24),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
