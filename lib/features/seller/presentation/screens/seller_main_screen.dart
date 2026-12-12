import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/seller/presentation/screens/seller_business_profile_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_create_promotion_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_groups_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_buying_group_promotions_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_dashboard_screen.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/l10n/l10n.dart';

class SellerMainScreen extends StatefulWidget {
  final UserModel user;
  final SellerPromotionRepository? promotionRepository;
  final BuyingGroupRepository? buyingGroupRepository;

  const SellerMainScreen({
    super.key,
    required this.user,
    this.promotionRepository,
    this.buyingGroupRepository,
  });

  @override
  State<SellerMainScreen> createState() => _SellerMainScreenState();
}

class _SellerMainScreenState extends State<SellerMainScreen> {
  int _selectedIndex = 0;

  void _onSwitchTab(int index) {
    setState(() {
      _selectedIndex = index.clamp(0, 4);
    });
  }

  void _openCreatePromotion() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BuyingGroupsRepositoryScope(
          user: widget.user,
          promotionRepository: widget.promotionRepository,
          buyingGroupRepository: widget.buyingGroupRepository,
          child: const SellerCreatePromotionScreen(),
        ),
      ),
    );
  }

  Widget _buildTabNavigator(Widget child) {
    return Navigator(
      onGenerateRoute: (settings) =>
          MaterialPageRoute<void>(settings: settings, builder: (_) => child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BuyingGroupsRepositoryScope(
      user: widget.user,
      promotionRepository: widget.promotionRepository,
      buyingGroupRepository: widget.buyingGroupRepository,
      child: Builder(
        builder: (context) {
          final tabs = [
            _buildTabNavigator(
              SellerWorkspaceDashboardScreen(
                onSwitchTab: _onSwitchTab,
                onCreatePromotion: _openCreatePromotion,
              ),
            ),
            _buildTabNavigator(const SellerPromotionsScreen()),
            _buildTabNavigator(const SellerGroupsScreen(embedded: true)),
            _buildTabNavigator(const SellerMessagesScreen()),
            _buildTabNavigator(
              SellerBusinessProfileScreen(onSwitchTab: _onSwitchTab),
            ),
          ];

          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: IndexedStack(index: _selectedIndex, children: tabs),
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onSwitchTab,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: AppColors.textGrey,
                selectedFontSize: 10,
                unselectedFontSize: 10,
                elevation: 0,
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.dashboard_outlined),
                    activeIcon: const Icon(Icons.dashboard),
                    label: l10n.navDashboard,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.local_offer_outlined),
                    activeIcon: const Icon(Icons.local_offer),
                    label: l10n.navPromotions,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.people_outline),
                    activeIcon: const Icon(Icons.people),
                    label: l10n.navGroups,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.chat_bubble_outline),
                    activeIcon: const Icon(Icons.chat_bubble),
                    label: l10n.navMessages,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.store_outlined),
                    activeIcon: const Icon(Icons.store),
                    label: l10n.navBusiness,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
