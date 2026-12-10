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
            // AUTHENTICATED USER
            if (state is AuthSuccess) {
              // ADMIN WORKSPACE
              if (state.user.role.toLowerCase() == 'admin') {
                return AdminMainScreen(user: state.user);
              }

              // BUYER WORKSPACE
              if (state.user.isCustomer) {
                return BlocProvider<PromotionCubit>(
                  key: ValueKey(state.user.uid),
                  create: (_) => PromotionCubit()..loadPromotions(),
                  child: BuyerMainScreen(user: state.user),
                );
              }

              // SELLER WORKSPACE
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

              // UNKNOWN ROLE
              return AuthenticatedScreen(user: state.user);
            }

            // INCOMPLETE GOOGLE PROFILE
            if (state is AuthProfileRequired) {
              return _buildProfileRecovery(state);
            }

            // SIGNED OUT
            if (state is AuthSignedOut || state is AuthInitial) {
              return const WelcomeScreen();
            }

            // LOADING
            if (state is AuthLoading) {
              return _buildLoadingScreen();
            }

            // ERROR
            if (state is AuthError) {
              return _buildErrorScreen(state.message);
            }

            return const WelcomeScreen();
          },
        );
      },
    );
  }

  // PROFILE RECOVERY

  Widget _buildProfileRecovery(AuthProfileRequired state) {
    final l10n = context.l10n;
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
                l10n.completeProfile,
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
                child: Text(l10n.continueProfileSetup),
              ),
              TextButton(
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // LOADING SCREEN

  Widget _buildLoadingScreen() {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.appTitle,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              l10n.loadingAccount,
              style: const TextStyle(color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR SCREEN

  Widget _buildErrorScreen(String message) {
    final l10n = context.l10n;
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
                l10n.unableToLoadAccount,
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
              ElevatedButton(onPressed: _retry, child: Text(l10n.tryAgain)),
              TextButton(
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
