import 'package:flutter/material.dart';

import '../../features/buying_groups/providers/buying_groups_repository_scope.dart';
import '../../features/buying_groups/screens/seller/seller_business_profile_screen.dart';
import '../../features/buying_groups/screens/seller/seller_groups_screen.dart';
import '../../models/user_model.dart';
import '../../theme/app_colors.dart';
import 'create_promotion_screen.dart';
import 'seller_dashboard_screen.dart';
import 'seller_promotions_screen.dart';

class SellerMainScreen extends StatefulWidget {
  final UserModel user;

  const SellerMainScreen({super.key, required this.user});

  @override
  State<SellerMainScreen> createState() => _SellerMainScreenState();
}

class _SellerMainScreenState extends State<SellerMainScreen> {
  int _selectedIndex = 0;

  void _onSwitchTab(int index) {
    if (mounted) {
      setState(() => _selectedIndex = index.clamp(0, 4));
    }
  }

  void _showComingSoon(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title is coming soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return SellerDashboardScreen(user: widget.user);

      case 1:
        return SellerPromotionsScreen(
          onCreatePromotion: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CreatePromotionScreen(user: widget.user),
              ),
            );
          },
          onEditPromotion: (promotion) {
            _showComingSoon('Edit promotion');
          },
        );

      case 2:
        return BuyingGroupsRepositoryNavigator(
          user: widget.user,
          child: const SellerGroupsScreen(embedded: true),
        );

      case 3:
        return BuyingGroupsRepositoryNavigator(
          user: widget.user,
          child: const SellerMessagesScreen(),
        );

      case 4:
        return BuyingGroupsRepositoryNavigator(
          user: widget.user,
          child: SellerBusinessProfileScreen(onSwitchTab: _onSwitchTab),
        );

      default:
        return SellerDashboardScreen(user: widget.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: _buildCurrentScreen()),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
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
  }
}
