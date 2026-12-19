import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/core/theme/app_colors.dart';

import 'package:codeal/features/admin/presentation/screens/admin_home_screen.dart';
import 'package:codeal/features/admin/presentation/screens/admin_buyers_screen.dart';
import 'package:codeal/features/admin/presentation/screens/admin_sellers_screen.dart';
import 'package:codeal/features/admin/presentation/screens/admin_promotions_screen.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/notifications/presentation/widgets/notification_bell.dart';

class AdminMainScreen extends StatefulWidget {
  final UserModel user;

  const AdminMainScreen({super.key, required this.user});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;

  void _changeTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.logOut),
        content: Text(ctx.l10n.adminSignOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.logOut),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [
      AdminHomeScreen(adminName: widget.user.fullName, onOpenTab: _changeTab),
      const AdminBuyersScreen(),
      const AdminSellersScreen(),
      AdminPromotionsScreen(adminId: widget.user.uid),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CoDeal',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.adminDashboardLabel,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 9,
                letterSpacing: 1,
              ),
            ),
          ],
        ),

        actions: [
          const NotificationBell(color: AppColors.primary),
          const SizedBox(width: 4),
          CircleAvatar(
            backgroundColor: const Color(0xFFE6F1EB),
            child: Text(
              widget.user.fullName.isEmpty
                  ? 'A'
                  : widget.user.fullName[0].toUpperCase(),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.primary),
          ),
        ],
      ),

      body: SafeArea(
        top: false,
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _changeTab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE6F1EB),
        elevation: 0,

        destinations: [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: l10n.adminOverviewTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: l10n.adminBuyersTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: l10n.adminSellersTab,
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: l10n.adminPromotionsTab,
          ),
        ],
      ),
    );
  }
}
