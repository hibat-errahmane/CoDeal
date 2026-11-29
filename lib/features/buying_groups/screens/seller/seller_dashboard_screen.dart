import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/buying_group.dart';
import '../../models/seller_promotion.dart';
import '../../repositories/buying_group_repository.dart';
import '../../repositories/seller_promotion_repository.dart';
import '../../widgets/buying_group_components.dart';
import '../groups/buying_group_detail_screen.dart';
import 'role_switch_action.dart';
import 'seller_create_promotion_screen.dart';
import 'seller_manage_promotion_screen.dart';
import 'seller_orders_screens.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key, this.onSwitchTab});

  final ValueChanged<int>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final promoRepo = context.watch<SellerPromotionRepository>();
    final groupRepo = context.watch<BuyingGroupRepository>();
    final profile = promoRepo.businessProfile;
    final sellerPromos = promoRepo.promotionsForSeller(profile.sellerId);
    final activePromos = sellerPromos.where((p) => p.isLive).toList();
    final promoIds = sellerPromos.map((p) => p.id).toSet();
    final sellerGroups = groupRepo.groups
        .where((g) => promoIds.contains(g.promotionId))
        .toList();

    final now = groupRepo.currentTime;
    final pendingOrdersCount = sellerGroups.where((g) {
      final phase = g.currentPhase(now);
      return phase == GroupLifecyclePhase.awaitingSeller ||
          phase == GroupLifecyclePhase.targetReached;
    }).length;
    final participatingBuyers = sellerGroups.fold<int>(
      0,
      (sum, g) => sum + g.activeParticipantCount,
    );
    final completedGroups = sellerGroups.where((g) {
      final phase = g.currentPhase(now);
      return phase == GroupLifecyclePhase.completed ||
          phase == GroupLifecyclePhase.preparing ||
          phase == GroupLifecyclePhase.orderConfirmed ||
          phase == GroupLifecyclePhase.sellerConfirmed;
    }).toList();
    final unitsSold = completedGroups.fold<int>(
      0,
      (sum, g) => sum + g.committedQuantity,
    );
    final grossOrderValue = completedGroups.fold<int>(
      0,
      (sum, g) => sum + (g.committedQuantity * g.unitPrice),
    );
    final commission = (grossOrderValue * 0.05).round();

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 26,
              errorBuilder: (_, _, _) => const Icon(
                Icons.eco_outlined,
                color: BuyingGroupColors.green,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CoDeal',
                  style: TextStyle(
                    color: BuyingGroupColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                Text(
                  'SELLER WORKSPACE',
                  style: TextStyle(
                    color: BuyingGroupColors.green,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          const AppRoleSwitchButton(isSellerWorkspace: true),
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: BuyingGroupColors.ink,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    pendingOrdersCount > 0
                        ? '$pendingOrdersCount group awaiting seller approval.'
                        : 'You are up to date.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // Store header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: BuyingGroupColors.green,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.storeName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          profile.verificationState ==
                                  BusinessVerificationState.verified
                              ? Icons.verified_outlined
                              : Icons.pending_outlined,
                          size: 14,
                          color: BuyingGroupColors.green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          profile.verificationState ==
                                  BusinessVerificationState.verified
                              ? 'Verified business'
                              : 'Verification in progress',
                          style: const TextStyle(
                            fontSize: 11,
                            color: BuyingGroupColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Hero card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: BuyingGroupColors.greenDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      color: Color(0xFFC8E5D1),
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'YOUR BUSINESS, GROWING TOGETHER',
                      style: TextStyle(
                        color: Color(0xFFC8E5D1),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Small groups.\nBig possibilities.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your promotions are bringing $participatingBuyers buyers together. Here\'s the latest at ${profile.storeName}.',
                  style: const TextStyle(
                    color: Color(0xFFD4E4DB),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 6 KPI metrics (2 rows of 3)
          Row(
            children: [
              _KpiTile(
                value: '${activePromos.length}',
                label: 'Active\npromotions',
              ),
              const SizedBox(width: 8),
              _KpiTile(value: '$pendingOrdersCount', label: 'Pending\norder'),
              const SizedBox(width: 8),
              _KpiTile(
                value: '$participatingBuyers',
                label: 'Participating\nbuyers',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _KpiTile(value: '$unitsSold', label: 'Units sold'),
              const SizedBox(width: 8),
              _KpiTile(
                value: '${_formatDzd(commission)} DZD',
                label: 'Theoretical 5%\ncommission',
                compactValue: true,
              ),
              const SizedBox(width: 8),
              _KpiTile(
                value: '${completedGroups.length}',
                label: 'Completed\ngroup',
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            '5% of ${_formatDzd(grossOrderValue)} DZD = ${_formatDzd(commission)} DZD, illustrative only. Never collected revenue. CoDeal does not process funds.',
            style: const TextStyle(
              fontSize: 11,
              color: BuyingGroupColors.muted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerOrderManagementScreen(),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                'Manage orders · $pendingOrdersCount pending',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerCreatePromotionScreen(),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Create Promotion',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Recent activity
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent activity',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              TextButton(
                onPressed: () => onSwitchTab?.call(2),
                child: const Text(
                  'View groups',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.green,
                  ),
                ),
              ),
            ],
          ),
          SurfaceCard(
            child: Column(
              children: [
                if (sellerGroups.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No buyer group activity yet.',
                      style: TextStyle(
                        color: BuyingGroupColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < sellerGroups.take(2).length; i++) ...[
                    if (i > 0) const Divider(height: 18),
                    _ActivityItem(
                      group: sellerGroups[i],
                      promotion: promoRepo.findById(
                        sellerGroups[i].promotionId,
                      ),
                      now: now,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              sellerGroups[i].currentPhase(now) ==
                                      GroupLifecyclePhase.awaitingSeller ||
                                  sellerGroups[i].currentPhase(now) ==
                                      GroupLifecyclePhase.targetReached
                              ? SellerApproveGroupScreen(
                                  groupId: sellerGroups[i].id,
                                )
                              : BuyingGroupDetailScreen(
                                  groupId: sellerGroups[i].id,
                                  isSellerView: true,
                                ),
                        ),
                      ),
                    ),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Promotion spotlight
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Promotion spotlight',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              TextButton(
                onPressed: () => onSwitchTab?.call(1),
                child: const Text(
                  'Manage',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.green,
                  ),
                ),
              ),
            ],
          ),
          if (activePromos.isNotEmpty)
            Builder(
              builder: (context) {
                final spotlight = activePromos.first;
                final assocGroups = sellerGroups
                    .where((g) => g.promotionId == spotlight.id)
                    .toList();
                final assocBuyers = assocGroups.fold<int>(
                  0,
                  (sum, g) => sum + g.activeParticipantCount,
                );
                return SurfaceCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SellerManagePromotionScreen(
                        promotionId: spotlight.id,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          spotlight.image,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 54,
                            height: 54,
                            color: BuyingGroupColors.greenTint,
                            child: const Icon(
                              Icons.shopping_bag,
                              color: BuyingGroupColors.green,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              spotlight.productName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: BuyingGroupColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${assocGroups.length} groups · $assocBuyers participating buyers',
                              style: const TextStyle(
                                fontSize: 11,
                                color: BuyingGroupColors.muted,
                              ),
                            ),
                            Text(
                              '${spotlight.tiers.length} price tiers · from ${spotlight.lowestPrice} DZD / unit',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: BuyingGroupColors.greenDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: BuyingGroupColors.muted,
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.value,
    required this.label,
    this.compactValue = false,
  });

  final String value;
  final String label;
  final bool compactValue;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SurfaceCard(
        padding: const EdgeInsets.all(12),
        borderRadius: 14,
        child: SizedBox(
          height: 66,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: compactValue ? 16 : 21,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: BuyingGroupColors.muted,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({
    required this.group,
    required this.promotion,
    required this.now,
    required this.onTap,
  });

  final BuyingGroup group;
  final SellerPromotion? promotion;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final phase = group.currentPhase(now);
    final isDone =
        phase == GroupLifecyclePhase.completed ||
        phase == GroupLifecyclePhase.preparing ||
        phase == GroupLifecyclePhase.targetReached ||
        phase == GroupLifecyclePhase.awaitingSeller;

    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: BuyingGroupColors.greenTint,
            child: Icon(
              isDone ? Icons.check : Icons.group_outlined,
              size: 16,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? BuyingGroupColors.greenTint
                        : BuyingGroupColors.amberTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isDone ? 'Target update' : 'New group',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: isDone
                          ? BuyingGroupColors.greenDark
                          : BuyingGroupColors.amber,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${group.creatorName} · ${group.name}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                Text(
                  '${promotion?.productName ?? ''} · ${group.activeParticipantCount} members · ${group.committedQuantity}/${group.targetQuantity} units · ${formatGroupDeadline(group.deadline)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDzd(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(s[i]);
  }
  return buffer.toString();
}
