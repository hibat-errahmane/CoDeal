import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/user_model.dart';
import '../../../../screens/seller/seller_dashboard_screen.dart';
import '../../repositories/seller_promotion_repository.dart';
import '../../widgets/buying_group_components.dart';
import 'seller_business_profile_screen.dart';
import 'seller_groups_screen.dart';
import 'seller_promotions_screen.dart';

class SellerWorkspaceShell extends StatefulWidget {
  const SellerWorkspaceShell({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<SellerWorkspaceShell> createState() => _SellerWorkspaceShellState();
}

class _SellerWorkspaceShellState extends State<SellerWorkspaceShell> {
  late int _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab.clamp(0, 4);
  }

  void _onSelectTab(int index) {
    setState(() => _currentTab = index);
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (_currentTab) {
      0 => _buildDashboardTab(context),
      1 => const SellerPromotionsScreen(),
      2 => const SellerGroupsScreen(),
      3 => const SellerMessagesScreen(),
      _ => SellerBusinessProfileScreen(onSwitchTab: _onSelectTab),
    };

    return Scaffold(
      body: body,
      bottomNavigationBar: SellerBottomNav(
        currentIndex: _currentTab,
        onTap: _onSelectTab,
      ),
    );
  }

  /// Builds the dashboard tab using the main-branch SellerDashboardScreen.
  /// The user model is derived from the SellerPromotionRepository business profile.
  Widget _buildDashboardTab(BuildContext context) {
    final promoRepo = context.watch<SellerPromotionRepository>();
    final profile = promoRepo.businessProfile;
    final user = UserModel(
      uid: profile.sellerId,
      fullName: profile.ownerName,
      email: profile.email,
      phoneNumber: profile.phone,
      role: 'seller',
      storeName: profile.storeName,
      storeDescription: profile.description,
      storeCategory: profile.category,
      storeAddress: profile.address,
      wilaya: profile.wilaya,
      commune: profile.city,
      storeWebsite: profile.website,
      termsAccepted: true,
    );
    return SellerDashboardScreen(user: user);
  }
}
