
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/user_model.dart';
import '../../theme/app_colors.dart';
import '../../bloc/auth/auth_cubit.dart';
import '../../bloc/auth/auth_state.dart';

class AuthenticatedScreen extends StatelessWidget {
  final UserModel user;

  const AuthenticatedScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final isSeller = user.role.toLowerCase() == 'seller';

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },

      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.background,

          appBar: AppBar(
            backgroundColor: Colors.white,
            automaticallyImplyLeading: false,

            title: const Text(
              'CoDeal',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),

            actions: [
              IconButton(
                tooltip: 'Sign out',
                onPressed: isLoading
                    ? null
                    : () {
                        context.read<AuthCubit>().signOut();
                      },
                icon: const Icon(
                  Icons.logout,
                  color: AppColors.primary,
                ),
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
                    'Welcome, ${user.fullName}!',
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
                      isSeller
                          ? 'Seller account'
                          : 'Customer account',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'You are successfully authenticated.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textGrey,
                    ),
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
