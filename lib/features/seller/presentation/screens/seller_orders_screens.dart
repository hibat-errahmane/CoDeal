import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_chat_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_manage_promotion_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_shell.dart';

class SellerOrderManagementScreen extends StatefulWidget {
  const SellerOrderManagementScreen({super.key});

  @override
  State<SellerOrderManagementScreen> createState() =>
      _SellerOrderManagementScreenState();
}

class _SellerOrderManagementScreenState
    extends State<SellerOrderManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final promoRepo = context.watch<SellerPromotionRepository>();
    final groupRepo = context.watch<BuyingGroupCubit>();
    final profile = promoRepo.businessProfile;
    final promoIds = promoRepo
        .promotionsForSeller(profile.sellerId)
        .map((p) => p.id)
        .toSet();
    final sellerGroups = groupRepo.groups
        .where((g) => promoIds.contains(g.promotionId))
        .toList();
    final now = groupRepo.currentTime;

    final awaiting = sellerGroups.where((g) {
      final p = g.currentPhase(now);
      return p == GroupLifecyclePhase.awaitingSeller ||
          p == GroupLifecyclePhase.targetReached;
    }).toList();
    final confirmed = sellerGroups.where((g) {
      final p = g.currentPhase(now);
      return p == GroupLifecyclePhase.sellerConfirmed ||
          p == GroupLifecyclePhase.orderConfirmed;
    }).toList();
    final preparing = sellerGroups
        .where((g) => g.currentPhase(now) == GroupLifecyclePhase.preparing)
        .toList();
    final delivered = sellerGroups
        .where((g) => g.currentPhase(now) == GroupLifecyclePhase.delivered)
        .toList();
    final completed = sellerGroups
        .where((g) => g.currentPhase(now) == GroupLifecyclePhase.completed)
        .toList();
    final closed = sellerGroups.where((g) {
      final p = g.currentPhase(now);
      return p == GroupLifecyclePhase.cancelled ||
          p == GroupLifecyclePhase.sellerRejected ||
          p == GroupLifecyclePhase.expired;
    }).toList();

    final buyerOrdersCount = [
      ...confirmed,
      ...preparing,
      ...delivered,
      ...completed,
    ].fold<int>(0, (sum, g) => sum + g.activeParticipantCount);

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Order management',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'SELLER WORKSPACE',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your orders, without checkout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${awaiting.length} group awaiting acceptance · $buyerOrdersCount buyer orders\nFilter by fulfilment status below.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          _OrderStatusButton(
            label: awaiting.isNotEmpty
                ? 'Awaiting Seller · ${awaiting.first.name}'
                : 'Awaiting Seller · ${awaiting.length} groups',
            isPrimary: true,
            onTap: awaiting.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SellerApproveGroupScreen(groupId: awaiting.first.id),
                    ),
                  )
                : () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No groups awaiting seller approval.'),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          _OrderStatusButton(
            label: confirmed.isNotEmpty
                ? 'Order Confirmed · ${confirmed.first.name}'
                : 'Order Confirmed · ${confirmed.length}',
            onTap: confirmed.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SellerPrepareOrderScreen(groupId: confirmed.first.id),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 10),
          _OrderStatusButton(
            label: preparing.isNotEmpty
                ? 'Preparing · ${preparing.first.name}'
                : 'Preparing · ${preparing.length}',
            onTap: preparing.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SellerPrepareOrderScreen(groupId: preparing.first.id),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 10),
          _OrderStatusButton(
            label: delivered.isNotEmpty
                ? 'Delivered / Collected · ${delivered.first.name}'
                : 'Delivered / Collected · ${delivered.length}',
            onTap: delivered.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SellerPrepareOrderScreen(groupId: delivered.first.id),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 10),
          _OrderStatusButton(
            label: completed.isNotEmpty
                ? 'Completed · ${completed.first.name}'
                : 'Completed · ${completed.length}',
            onTap: completed.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SellerPrepareOrderScreen(groupId: completed.first.id),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 10),
          _OrderStatusButton(
            label: 'Cancelled / rejected groups (${closed.length})',
            onTap: closed.isNotEmpty
                ? () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${closed.length} closed groups in history.',
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),

          const SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Committed stock stays reserved',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Acceptance requires stock for the entire group. Stock cannot fall below reserved units. Price edits affect only future groups.',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Back to dashboard',
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          SurfaceCard(
            backgroundColor: BuyingGroupColors.greenTint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'You\'re up to date',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Refresh to check current availability. Saved commitments stay protected.',
                  style: TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => setState(() {}),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: BuyingGroupColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Refresh latest updates',
                      style: TextStyle(
                        fontSize: 12,
                        color: BuyingGroupColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _OrderStatusButton extends StatelessWidget {
  const _OrderStatusButton({
    required this.label,
    this.isPrimary = false,
    this.onTap,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed:
            onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No orders in this status right now.'),
                ),
              );
            },
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? BuyingGroupColors.green : Colors.white,
          foregroundColor: isPrimary
              ? Colors.white
              : BuyingGroupColors.greenDark,
          elevation: 0,
          side: isPrimary
              ? null
              : const BorderSide(color: BuyingGroupColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
    );
  }
}

class SellerApproveGroupScreen extends StatefulWidget {
  const SellerApproveGroupScreen({super.key, required this.groupId});

  final String groupId;

  @override
  State<SellerApproveGroupScreen> createState() =>
      _SellerApproveGroupScreenState();
}

class _SellerApproveGroupScreenState extends State<SellerApproveGroupScreen> {
  bool _working = false;

  Future<void> _acceptGroup(BuyingGroup group) async {
    setState(() => _working = true);
    try {
      await context.read<BuyingGroupCubit>().approveGroup(groupId: group.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Accepted ${group.name} and created ${group.activeParticipantCount} buyer orders.',
          ),
          backgroundColor: BuyingGroupColors.green,
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SellerPrepareOrderScreen(groupId: group.id),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _rejectGroup(BuyingGroup group) async {
    setState(() => _working = true);
    try {
      await context.read<BuyingGroupCubit>().rejectGroup(groupId: group.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Group rejected and all commitments released.'),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupRepo = context.watch<BuyingGroupCubit>();
    final promoRepo = context.watch<SellerPromotionRepository>();
    final group = groupRepo.findById(widget.groupId);

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Approve group')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final promo = promoRepo.findById(group.promotionId);
    final groupValue = group.committedQuantity * group.unitPrice;
    final commission = (groupValue * 0.05).round();

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Approve group',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'SELLER WORKSPACE',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Awaiting Seller · Review group',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.name} · CD-G1048\n'
                  'Exact participants ${group.activeParticipantCount}/${group.targetParticipants} · Quantity ${group.committedQuantity}/${group.targetQuantity}\n'
                  'Both targets reached · Joining locked',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.45,
                  ),
                ),
                if (group.deadline != null) ...[
                  const SizedBox(height: 8),
                  GroupDeadlineLabel(deadline: group.deadline),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stock and protected pricing',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${promo?.productName ?? group.name} · ${group.committedQuantity} × ${group.unitPrice} DZD\n'
                  'Group order value: $groupValue DZD\n'
                  '${group.committedQuantity} units reserved from ${promo?.totalStock ?? 34}-unit stock\n'
                  'Committed prices cannot be raised.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buyer commitments',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 8),
                for (final p in group.activeParticipants)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${p.userName} · ${p.quantity} units · ${p.quantity * group.unitPrice} DZD',
                      style: const TextStyle(
                        fontSize: 12,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Confirm fulfilment',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.deliveryAvailable ? "Free delivery or pickup" : "Pickup only"} · ${group.location}\n'
                  'Acceptance automatically creates ${group.activeParticipantCount} buyer orders.\n'
                  'CoDeal never processes payments.\n'
                  'Theoretical 5% commission: $commission DZD. Not collected revenue.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _working ? null : () => _acceptGroup(group),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Accept and create buyer orders',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: _working ? null : () => _rejectGroup(group),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Reject · stock unavailable',
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: promo == null
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SellerManagePromotionScreen(promotionId: promo.id),
                      ),
                    ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Review stock conflict',
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SellerPrepareOrderScreen extends StatefulWidget {
  const SellerPrepareOrderScreen({super.key, required this.groupId});

  final String groupId;

  @override
  State<SellerPrepareOrderScreen> createState() =>
      _SellerPrepareOrderScreenState();
}

class _SellerPrepareOrderScreenState extends State<SellerPrepareOrderScreen> {
  bool _readyNotified = false;

  Future<void> _completeHandover(BuyingGroup group) async {
    await context.read<BuyingGroupCubit>().advanceOrderPhase(
      groupId: group.id,
      nextPhase: GroupLifecyclePhase.completed,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Handover confirmed! Order marked Completed.'),
        backgroundColor: BuyingGroupColors.green,
      ),
    );
  }

  Future<void> _cancelOrder(BuyingGroup group) async {
    await context.read<BuyingGroupCubit>().rejectGroup(groupId: group.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order cancelled and reserved units released.'),
        backgroundColor: BuyingGroupColors.red,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final groupRepo = context.watch<BuyingGroupCubit>();
    final promoRepo = context.watch<SellerPromotionRepository>();
    final group = groupRepo.findById(widget.groupId);

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Prepare order')),
        body: const Center(child: Text('Order not found.')),
      );
    }

    final promo = promoRepo.findById(group.promotionId);
    final leadBuyer = group.activeParticipants.isNotEmpty
        ? group.activeParticipants.first
        : null;
    final phase = group.currentPhase(groupRepo.currentTime);
    final isCompleted = phase == GroupLifecyclePhase.completed;

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Prepare order',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'SELLER WORKSPACE',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCompleted ? 'Completed · CD-1048' : 'Preparing · CD-1048',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${leadBuyer?.userName ?? group.creatorName} · ${group.committedQuantity} × ${group.unitPrice} DZD\n'
                  'Protected order total ${group.committedQuantity * group.unitPrice} DZD\n'
                  'Seller Confirmed → Order Confirmed → Preparing${isCompleted ? " → Completed" : ""}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fulfilment choice',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pickup · ${promo?.sellerName ?? 'Verdant Market'}, ${group.location}\n'
                  'Opening hours · 09:00–18:00\n'
                  'Verify code 4826 at handover.\n'
                  'Delivery is optional; agree it with the buyer.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () async {
                await groupRepo.advanceOrderPhase(
                  groupId: group.id,
                  nextPhase: GroupLifecyclePhase.preparing,
                );
                if (!mounted) return;
                setState(() => _readyNotified = true);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Buyer notified: order is ready for pickup!'),
                    backgroundColor: BuyingGroupColors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _readyNotified
                    ? 'Pickup notification sent ✓'
                    : 'Ready for pickup · notify buyer',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: isCompleted ? null : () => _completeHandover(group),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isCompleted
                    ? 'Handover completed ✓'
                    : 'Confirm handover and complete',
                style: const TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      GroupChatScreen(group: group, promotion: promo),
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Contact buyer',
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          const SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cancellation and stock issues',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Record a reason before fulfilment. Notify the buyer and release reserved units once. Settlement arrangements are outside CoDeal.',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: isCompleted ? null : () => _cancelOrder(group),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cancel · unable to fulfil',
                style: TextStyle(
                  color: BuyingGroupColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerWorkspaceShell(initialTab: 0),
                ),
                (route) => false,
              ),
              child: const Text(
                'Back to dashboard',
                style: TextStyle(color: BuyingGroupColors.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
