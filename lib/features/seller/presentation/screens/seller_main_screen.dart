import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';
import 'package:codeal/features/seller/presentation/screens/seller_business_profile_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_create_promotion_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_groups_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_buying_group_promotions_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_dashboard_screen.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/core/theme/app_colors.dart';

class SellerMainScreen extends StatefulWidget {
  final UserModel user;

  const SellerMainScreen({super.key, required this.user});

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
    return BuyingGroupsRepositoryScope(
      user: widget.user,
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
              child: IndexedStack(
                index: _selectedIndex,
                children: tabs,
              ),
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
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined),
                    activeIcon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.local_offer_outlined),
                    activeIcon: Icon(Icons.local_offer),
                    label: 'Promotions',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.people_outline),
                    activeIcon: Icon(Icons.people),
                    label: 'Groups',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.chat_bubble_outline),
                    activeIcon: Icon(Icons.chat_bubble),
                    label: 'Messages',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.store_outlined),
                    activeIcon: Icon(Icons.store),
                    label: 'Business',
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
