import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/admin/presentation/screens/admin_main_screen.dart';

import 'package:codeal/features/promotions/logic/seller_promotion_cubit.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/features/promotions/logic/promotion_cubit.dart';

import 'package:codeal/core/theme/app_colors.dart';

import 'package:codeal/features/buyer/presentation/screens/buyer_main_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_main_screen.dart';

import 'package:codeal/features/auth/presentation/screens/welcome_screen.dart';
import 'package:codeal/features/auth/presentation/screens/authenticated_screen.dart';
import 'package:codeal/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:codeal/l10n/l10n.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<void> _sessionCheck;

  @override
  void initState() {
    super.initState();

    _sessionCheck = context.read<AuthCubit>().checkCurrentUser();
  }

  void _retry() {
    setState(() {
      _sessionCheck = context.read<AuthCubit>().checkCurrentUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _sessionCheck,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _buildLoadingScreen();
        }

        return BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthSuccess) {
              if (state.user.role.toLowerCase() == 'admin') {
                return AdminMainScreen(user: state.user);
              }

              if (state.user.isCustomer) {
                return BlocProvider<PromotionCubit>(
                  key: ValueKey(state.user.uid),
                  create: (_) => PromotionCubit()..loadPromotions(),
                  child: BuyerMainScreen(user: state.user),
                );
              }

              if (state.user.isSeller) {
                return MultiBlocProvider(
                  key: ValueKey(state.user.uid),
                  providers: [
                    BlocProvider<PromotionCubit>(
                      create: (_) => PromotionCubit()..loadPromotions(),
                    ),

                    BlocProvider<SellerPromotionCubit>(
                      create: (_) =>
                          SellerPromotionCubit(sellerId: state.user.uid)
                            ..loadPromotions(),
                    ),
                  ],
                  child: SellerMainScreen(user: state.user),
                );
              }

              return AuthenticatedScreen(user: state.user);
            }

            if (state is AuthProfileRequired) {
              return _buildProfileRecovery(state);
            }

            if (state is AuthSignedOut || state is AuthInitial) {
              return const WelcomeScreen();
            }

            if (state is AuthLoading) {
              return _buildLoadingScreen();
            }

            if (state is AuthError) {
              return _buildErrorScreen(state.message);
            }

            return const WelcomeScreen();
          },
        );
      },
    );
  }

  Widget _buildProfileRecovery(AuthProfileRequired state) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_add_outlined,
                size: 65,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.completeYourProfile,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                state.profile.email,
                style: const TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CompleteProfileScreen(profile: state.profile),
                    ),
                  );

                  if (!mounted) return;

                  _retry();
                },
                child: Text(context.l10n.continueProfileSetup),
              ),
              TextButton(
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
                child: Text(context.l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'CoDeal',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              context.l10n.loadingYourAccount,
              style: const TextStyle(color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String message) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 20),
              Text(
                context.l10n.unableToLoadYourAccount,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _retry,
                child: Text(context.l10n.tryAgain),
              ),
              TextButton(
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
                child: Text(context.l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
