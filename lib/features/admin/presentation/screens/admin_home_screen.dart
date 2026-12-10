
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/admin/presentation/widgets/admin_widgets.dart';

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
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const AdminEmptyState(
            message: 'Unable to load dashboard statistics.',
          );
        }

        final docs = snapshot.data?.docs ?? [];

        final buyers = docs.where((doc) {
          final role = (doc.data()['role'] ?? '')
              .toString().toLowerCase();
          return role == 'customer' || role == 'buyer';
        }).toList();

        final sellers = docs.where((doc) {
          return (doc.data()['role'] ?? '')
                  .toString()
                  .toLowerCase() == 'seller';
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
                    const Text(
                      'MARKETPLACE MANAGEMENT',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Welcome, ${adminName.isEmpty ? 'Admin' : adminName}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Manage your buyers, sellers and marketplace promotions.',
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

            const AdminSectionTitle(
              title: 'Marketplace overview',
              subtitle: 'Account statistics',
            ),

            const SizedBox(height: 12),

            if (snapshot.connectionState == ConnectionState.waiting)
              const LinearProgressIndicator(
                color: AppColors.primary,
              )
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
                    title: 'Total buyers',
                    value: '${buyers.length}',
                    icon: Icons.shopping_bag_outlined,
                  ),
                  AdminStatCard(
                    title: 'Total sellers',
                    value: '${sellers.length}',
                    icon: Icons.storefront_outlined,
                  ),
                  AdminStatCard(
                    title: 'Total accounts',
                    value: '${buyers.length + sellers.length}',
                    icon: Icons.people_outline,
                  ),
                  AdminStatCard(
                    title: 'Suspended accounts',
                    value: '$suspended',
                    icon: Icons.block_outlined,
                  ),
                ],
              ),

            const SizedBox(height: 24),

            const AdminSectionTitle(
              title: 'Quick management',
              subtitle: 'Choose a section to manage',
            ),

            const SizedBox(height: 12),

            _QuickAction(
              icon: Icons.shopping_bag_outlined,
              title: 'Manage buyers',
              subtitle: 'View and manage customer accounts',
              onTap: () => onOpenTab(1),
            ),

            _QuickAction(
              icon: Icons.storefront_outlined,
              title: 'Manage sellers',
              subtitle: 'View and manage seller accounts',
              onTap: () => onOpenTab(2),
            ),

            _QuickAction(
              icon: Icons.inventory_2_outlined,
              title: 'Manage promotions',
              subtitle: 'Review and moderate listings',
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
              Icon(
                icon,
                size: 28,
                color: AppColors.primary,
              ),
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
