import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';

import 'package:codeal/features/saved_promotions/data/saved_promotion_repository.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_cubit.dart';

import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/create_buying_group_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_shell.dart';

import 'package:codeal/core/config/firebase_options.dart';
import 'package:codeal/core/services/notification_service.dart';
import 'package:codeal/features/auth/presentation/screens/auth_gate.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen2.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen3.dart';

Future<void> initMyApp() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await NotificationService.instance.init();
  } catch (error) {
    debugPrint('Push notifications are unavailable: $error');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initMyApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Existing authentication Cubit
        BlocProvider(create: (_) => AuthCubit()),

        // SQLite Saved Promotions Cubit
        BlocProvider(
          create: (_) => SavedPromotionsCubit(SavedPromotionRepository()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CoDeal',
        scaffoldMessengerKey: NotificationService.instance.messengerKey,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145C46)),
          scaffoldBackgroundColor: const Color(0xFFF4F6F3),
          fontFamily: GoogleFonts.inter().fontFamily,
        ),
        home: const AuthGate(),
        routes: {
          '/onboarding': (context) => const OnboardingScreen(),
          '/onboarding2': (context) => const OnboardingScreen2(),
          '/onboarding3': (context) => const OnboardingScreen3(),

          '/buying-groups': (context) {
            final promotionId = ModalRoute.of(context)?.settings.arguments;

            return LiveBuyingGroupsRoute(
              child: BuyingGroupsScreen(
                showBackButton: true,
                promotionId: promotionId is String ? promotionId : null,
              ),
            );
          },

          '/buying-groups/create': (context) {
            final promotionId = ModalRoute.of(context)?.settings.arguments;

            return LiveBuyingGroupsRoute(
              useNestedNavigator: false,
              child: CreateBuyingGroupScreen(
                initialPromotionId: promotionId is String ? promotionId : null,
              ),
            );
          },

          '/seller-workspace': (context) {
            final initialTab = ModalRoute.of(context)?.settings.arguments;

            return LiveBuyingGroupsRoute(
              sellerOnly: true,
              child: SellerWorkspaceShell(
                initialTab: initialTab is int ? initialTab : 0,
              ),
            );
          },
        },
      ),
    );
  }
}

/// Provides live buying-group repositories using the authenticated profile.
class LiveBuyingGroupsRoute extends StatelessWidget {
  const LiveBuyingGroupsRoute({
    super.key,
    required this.child,
    this.sellerOnly = false,
    this.useNestedNavigator = true,
  });

  final Widget child;
  final bool sellerOnly;
  final bool useNestedNavigator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is! AuthSuccess) {
          return _buildError(context, 'Sign in before opening buying groups.');
        }

        final user = state.user;

        if (sellerOnly && !user.isSeller) {
          return _buildError(
            context,
            'A seller account is required for this screen.',
          );
        }

        if (useNestedNavigator) {
          return BuyingGroupsRepositoryNavigator(user: user, child: child);
        }

        return BuyingGroupsRepositoryScope(user: user, child: child);
      },
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Go back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
