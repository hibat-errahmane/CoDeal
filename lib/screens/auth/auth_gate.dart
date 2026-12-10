import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../admin/admin_main_screen.dart';

import '../../bloc/seller_promotion/seller_promotion_cubit.dart';
import '../../bloc/auth/auth_cubit.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/promotion/promotion_cubit.dart';

import '../../theme/app_colors.dart';

import '../buyer/buyer_main_screen.dart';
import '../seller/seller_main_screen.dart';

import 'welcome_screen.dart';
import 'authenticated_screen.dart';
import 'complete_profile_screen.dart';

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
              const Text(
                'Complete your profile',
                style: TextStyle(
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
                child: const Text('Continue profile setup'),
              ),
              TextButton(
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // LOADING SCREEN

  Widget _buildLoadingScreen() {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'CoDeal',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 30),
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Loading your account...',
              style: TextStyle(color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR SCREEN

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
              const Text(
                'Unable to load your account',
                textAlign: TextAlign.center,
                style: TextStyle(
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
                child: const Text('Try again'),
              ),
              TextButton(
                onPressed: () {
                  context.read<AuthCubit>().signOut();
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
