import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:codeal/l10n/l10n.dart';

class AdminHomeScreen extends StatelessWidget {
  final String adminName;
  final ValueChanged<int> onOpenTab;

  const AdminHomeScreen({
    super.key,
    required this.adminName,
    required this.onOpenTab,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AdminEmptyState(message: l10n.adminLoadDashboardError);
        }

        final docs = snapshot.data?.docs ?? [];

        final buyers = docs.where((doc) {
          final role = (doc.data()['role'] ?? '').toString().toLowerCase();
          return role == 'customer' || role == 'buyer';
        }).toList();

        final sellers = docs.where((doc) {
          return (doc.data()['role'] ?? '').toString().toLowerCase() ==
              'seller';
        }).toList();

        final suspended = docs.where((doc) {
          return doc.data()['isSuspended'] == true;
        }).length;

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AdminCard(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.adminMarketManagement,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.adminWelcome(
                        adminName.isEmpty ? l10n.adminNameFallback : adminName,
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.adminHomeDescription,
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            AdminSectionTitle(
              title: l10n.adminOverview,
              subtitle: l10n.adminAccountStatistics,
            ),

            const SizedBox(height: 12),

            if (snapshot.connectionState == ConnectionState.waiting)
              const LinearProgressIndicator(color: AppColors.primary)
            else
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  AdminStatCard(
                    title: l10n.adminTotalBuyers,
                    value: '${buyers.length}',
                    icon: Icons.shopping_bag_outlined,
                  ),
                  AdminStatCard(
                    title: l10n.adminTotalSellers,
                    value: '${sellers.length}',
                    icon: Icons.storefront_outlined,
                  ),
                  AdminStatCard(
                    title: l10n.adminTotalAccounts,
                    value: '${buyers.length + sellers.length}',
                    icon: Icons.people_outline,
                  ),
                  AdminStatCard(
                    title: l10n.adminSuspendedAccounts,
                    value: '$suspended',
                    icon: Icons.block_outlined,
                  ),
                ],
              ),

            const SizedBox(height: 24),

            AdminSectionTitle(
              title: l10n.adminQuickManagement,
              subtitle: l10n.adminChooseManagementSection,
            ),

            const SizedBox(height: 12),

            _QuickAction(
              icon: Icons.shopping_bag_outlined,
              title: l10n.adminManageBuyers,
              subtitle: l10n.adminManageCustomersDescription,
              onTap: () => onOpenTab(1),
            ),

            _QuickAction(
              icon: Icons.storefront_outlined,
              title: l10n.adminManageSellers,
              subtitle: l10n.adminManageSellersDescription,
              onTap: () => onOpenTab(2),
            ),

            _QuickAction(
              icon: Icons.inventory_2_outlined,
              title: l10n.adminManagePromotions,
              subtitle: l10n.adminManagePromotionsDescription,
              onTap: () => onOpenTab(3),
            ),
          ],
        );
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: [
              Icon(icon, size: 28, color: AppColors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: AppColors.textGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
