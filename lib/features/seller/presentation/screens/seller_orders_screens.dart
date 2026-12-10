import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_chat_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_manage_promotion_screen.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_shell.dart';
import 'package:codeal/l10n/l10n.dart';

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
          children: [
            Text(
              context.l10n.orderManagementTitle,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              context.l10n.sellerWorkspaceHeader,
              style: const TextStyle(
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
                  context.l10n.ordersWithoutCheckout,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.sellerOrdersSummary(
                    awaiting.length,
                    buyerOrdersCount,
                  ),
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
                ? context.l10n.sellerStatusGroupLabel(
                    context.l10n.sellerStatusAwaitingAcceptance,
                    awaiting.first.name,
                  )
                : context.l10n.sellerStatusCountLabel(
                    context.l10n.sellerStatusAwaitingAcceptance,
                    awaiting.length,
                  ),
            isPrimary: true,
            onTap: awaiting.isNotEmpty
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SellerApproveGroupScreen(groupId: awaiting.first.id),
                    ),
                  )
                : () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.noGroupsAwaitingApproval),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          _OrderStatusButton(
            label: confirmed.isNotEmpty
                ? context.l10n.sellerStatusGroupLabel(
                    context.l10n.sellerStatusOrderConfirmed,
                    confirmed.first.name,
                  )
                : context.l10n.sellerStatusCountLabel(
                    context.l10n.sellerStatusOrderConfirmed,
                    confirmed.length,
                  ),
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
                ? context.l10n.sellerStatusGroupLabel(
                    context.l10n.sellerStatusPreparing,
                    preparing.first.name,
                  )
                : context.l10n.sellerStatusCountLabel(
                    context.l10n.sellerStatusPreparing,
                    preparing.length,
                  ),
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
                ? context.l10n.sellerStatusGroupLabel(
                    context.l10n.sellerStatusDeliveredCollected,
                    delivered.first.name,
                  )
                : context.l10n.sellerStatusCountLabel(
                    context.l10n.sellerStatusDeliveredCollected,
                    delivered.length,
                  ),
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
                ? context.l10n.sellerStatusGroupLabel(
                    context.l10n.sellerStatusCompleted,
                    completed.first.name,
                  )
                : context.l10n.sellerStatusCountLabel(
                    context.l10n.sellerStatusCompleted,
                    completed.length,
                  ),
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
            label: context.l10n.cancelledRejectedGroupsCount(closed.length),
            onTap: closed.isNotEmpty
                ? () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.l10n.closedGroupsHistoryCount(closed.length),
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.committedStockReservedTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.committedStockReservedDescription,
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
              child: Text(
                context.l10n.backToDashboard,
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
                Text(
                  context.l10n.sellerUpToDateTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.refreshAvailabilityDescription,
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
                    child: Text(
                      context.l10n.refreshLatestUpdates,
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
                SnackBar(content: Text(context.l10n.noOrdersInStatus)),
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
            context.l10n.acceptedGroupOrders(
              group.name,
              group.activeParticipantCount,
            ),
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
        SnackBar(
          content: Text(context.l10n.groupRejectedCommitmentsReleased),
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
        appBar: AppBar(title: Text(context.l10n.approveGroupTitle)),
        body: Center(child: Text(context.l10n.groupNotFound)),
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
          children: [
            Text(
              context.l10n.approveGroupTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              context.l10n.sellerWorkspaceHeader,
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
                  context.l10n.awaitingSellerReviewGroup,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.name} · CD-G1048\n'
                  '${context.l10n.exactParticipantsProgress(group.activeParticipantCount, group.targetParticipants, group.committedQuantity, group.targetQuantity)}\n'
                  '${context.l10n.bothTargetsReachedJoiningLocked}',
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
                Text(
                  context.l10n.stockAndProtectedPricing,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${context.l10n.groupProductQuantityPrice(promo?.productName ?? group.name, group.committedQuantity, formatPrice(group.unitPrice, context.l10n.dzdCurrency))}\n'
                  '${context.l10n.groupOrderValueAmount(formatPrice(groupValue, context.l10n.dzdCurrency))}\n'
                  '${context.l10n.unitsReservedFromStock(group.committedQuantity, promo?.totalStock ?? 34)}\n'
                  '${context.l10n.committedPricesCannotBeRaised}',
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
                Text(
                  context.l10n.buyerCommitmentsTitle,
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
                      context.l10n.buyerQuantityPrice(
                        p.userName,
                        p.quantity,
                        formatPrice(
                          p.quantity * group.unitPrice,
                          context.l10n.dzdCurrency,
                        ),
                      ),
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
                Text(
                  context.l10n.confirmFulfilmentTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.deliveryAvailable ? context.l10n.deliveryOrPickupAvailable : context.l10n.pickupOnly} · ${group.location}\n'
                  '${context.l10n.acceptanceCreatesBuyerOrders(group.activeParticipantCount)}\n'
                  '${context.l10n.coDealDoesNotProcessPayments}\n'
                  '${context.l10n.theoreticalCommissionNotCollected(formatPrice(commission, context.l10n.dzdCurrency))}',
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
              child: Text(
                context.l10n.acceptCreateBuyerOrders,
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
              child: Text(
                context.l10n.rejectStockUnavailable,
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
              child: Text(
                context.l10n.reviewStockConflict,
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
      SnackBar(
        content: Text(context.l10n.handoverConfirmedOrderCompleted),
        backgroundColor: BuyingGroupColors.green,
      ),
    );
  }

  Future<void> _cancelOrder(BuyingGroup group) async {
    await context.read<BuyingGroupCubit>().rejectGroup(groupId: group.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.orderCancelledReservedUnitsReleased),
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
        appBar: AppBar(title: Text(context.l10n.prepareOrderTitle)),
        body: Center(child: Text(context.l10n.orderNotFound)),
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
          children: [
            Text(
              context.l10n.prepareOrderTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              context.l10n.sellerWorkspaceHeader,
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
                  isCompleted
                      ? context.l10n.sellerCompletedOrderRef('CD-1048')
                      : context.l10n.sellerPreparingOrderRef('CD-1048'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${context.l10n.protectedOrderQuantityPrice(leadBuyer?.userName ?? group.creatorName, group.committedQuantity, formatPrice(group.unitPrice, context.l10n.dzdCurrency))}\n'
                  '${context.l10n.protectedOrderTotal(formatPrice(group.committedQuantity * group.unitPrice, context.l10n.dzdCurrency))}\n'
                  '${context.l10n.orderPhaseProgression(isCompleted ? ' → ${context.l10n.sellerStatusCompleted}' : '')}',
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
                Text(
                  context.l10n.fulfilmentChoiceTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${context.l10n.pickupAtSellerLocation(promo?.sellerName ?? 'Verdant Market', group.location)}\n'
                  '${context.l10n.openingHoursValue('09:00–18:00')}\n'
                  '${context.l10n.verifyHandoverCode('4826')}\n'
                  '${context.l10n.deliveryOptionalAgreeWithBuyer}',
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
                  SnackBar(
                    content: Text(
                      this.context.l10n.buyerPickupReadyNotification,
                    ),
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
                    ? context.l10n.pickupNotificationSent
                    : context.l10n.readyForPickupNotifyBuyer,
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
                    ? context.l10n.handoverCompletedCheck
                    : context.l10n.confirmHandoverAndComplete,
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
              child: Text(
                context.l10n.contactBuyerAction,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.cancellationAndStockIssues,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.cancellationBeforeFulfilmentDescription,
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
              child: Text(
                context.l10n.cancelUnableToFulfil,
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
              child: Text(
                context.l10n.backToDashboard,
                style: TextStyle(color: BuyingGroupColors.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
