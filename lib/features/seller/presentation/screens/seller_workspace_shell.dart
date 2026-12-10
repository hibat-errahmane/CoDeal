import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/seller/presentation/screens/seller_business_profile_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_dashboard_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_groups_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_buying_group_promotions_screen.dart';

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
      0 => _buildDashboardTab(),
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

  Widget _buildDashboardTab() =>
      SellerWorkspaceDashboardScreen(onSwitchTab: _onSelectTab);
}
