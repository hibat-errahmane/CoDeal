import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen2.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen3.dart';
import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/create_buying_group_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_shell.dart';
import 'package:codeal/l10n/l10n.dart';

/// Central place for route names and builders.
abstract final class AppRoutes {
  static const onboarding = '/onboarding';
  static const onboardingStep2 = '/onboarding2';
  static const onboardingStep3 = '/onboarding3';
  static const buyingGroups = '/buying-groups';
  static const createBuyingGroup = '/buying-groups/create';
  static const sellerWorkspace = '/seller-workspace';

  static Map<String, WidgetBuilder> get routes => {
    onboarding: (_) => const OnboardingScreen(),
    onboardingStep2: (_) => const OnboardingScreen2(),
    onboardingStep3: (_) => const OnboardingScreen3(),

    buyingGroups: (context) {
      final promotionId = ModalRoute.of(context)?.settings.arguments;

      return LiveBuyingGroupsRoute(
        child: BuyingGroupsScreen(
          showBackButton: true,
          promotionId: promotionId is String ? promotionId : null,
        ),
      );
    },

    createBuyingGroup: (context) {
      final promotionId = ModalRoute.of(context)?.settings.arguments;

      return LiveBuyingGroupsRoute(
        useNestedNavigator: false,
        child: CreateBuyingGroupScreen(
          initialPromotionId: promotionId is String ? promotionId : null,
        ),
      );
    },

    sellerWorkspace: (context) {
      final initialTab = ModalRoute.of(context)?.settings.arguments;

      return LiveBuyingGroupsRoute(
        sellerOnly: true,
        child: SellerWorkspaceShell(
          initialTab: initialTab is int ? initialTab : 0,
        ),
      );
    },
  };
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
                child: Text(context.l10n.goBack),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
