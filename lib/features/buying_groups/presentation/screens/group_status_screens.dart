import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

Widget groupLifecycleScreenFor(
  BuyingGroup group,
  DateTime now, {
  SellerPromotion? promotion,
}) {
  switch (group.currentPhase(now)) {
    case GroupLifecyclePhase.forming:
      return FormingGroupScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.targetReached:
      return TargetReachedScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.awaitingSeller:
      return AwaitingSellerScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.sellerConfirmed:
      return SellerConfirmedScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.sellerRejected:
      return SellerRejectedScreen(group: group);
    case GroupLifecyclePhase.orderConfirmed:
      return OrderConfirmedScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.preparing:
    case GroupLifecyclePhase.delivered:
      return OrderTrackingScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.completed:
      return OrderCompletedScreen(group: group, promotion: promotion);
    case GroupLifecyclePhase.cancelled:
      return CancelledGroupScreen(group: group);
    case GroupLifecyclePhase.expired:
      return ExpiredGroupScreen(group: group);
  }
}

class FormingGroupScreen extends StatelessWidget {
  const FormingGroupScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          context.l10n.groupFormingHeader,
          style: TextStyle(
            color: BuyingGroupColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.collectingCommitments,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.groupNeedsTargets(
                    group.name,
                    group.targetQuantity,
                    group.targetParticipants,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: DualProgressBar(
              participantsCurrent: group.activeParticipantCount,
              participantsTarget: group.targetParticipants,
              unitsCurrent: group.committedQuantity,
              unitsTarget: group.targetQuantity,
            ),
          ),
          if (promotion != null) ...[
            const SizedBox(height: 12),
            SurfaceCard(
              child: Text(
                context.l10n.dealProductName(promotion!.productName),
                style: const TextStyle(
                  fontSize: 13,
                  color: BuyingGroupColors.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class TargetReachedScreen extends StatelessWidget {
  const TargetReachedScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    final price = group.unitPrice;
    final total = group.committedQuantity * price;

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
              context.l10n.groupTargetReachedHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.targetReachedBothGoalsMet,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.bothTargetsSatisfiedSummary(
                    group.name,
                    group.targetParticipants,
                    group.targetQuantity,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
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
                DualProgressBar(
                  participantsCurrent: group.activeParticipantCount,
                  participantsTarget: group.targetParticipants,
                  unitsCurrent: group.committedQuantity,
                  unitsTarget: group.targetQuantity,
                ),
                const SizedBox(height: 10),
                Text(
                  context.l10n.bothTargetsJoiningLocked,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
                  context.l10n.unitPriceLocked(
                    formatPrice(price, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.currentAndTargetUnitPrice(
                    formatPrice(price, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.finalTierUnitsRemaining(0),
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.yourGroupTotal(
                    formatPrice(total, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.noChangesAfterGroupSuccess,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      AwaitingSellerScreen(group: group, promotion: promotion),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.viewSellerResponseStatus,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.groupDetailsBackAction,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AwaitingSellerScreen extends StatelessWidget {
  const AwaitingSellerScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    final seller = promotion?.sellerName ?? context.l10n.sellerNameFallback;
    final price = group.unitPrice;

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
              context.l10n.awaitingSellerHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.awaitingSellerTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.sellerCheckingStock(seller),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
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
                DualProgressBar(
                  participantsCurrent: group.activeParticipantCount,
                  participantsTarget: group.targetParticipants,
                  unitsCurrent: group.committedQuantity,
                  unitsTarget: group.targetQuantity,
                ),
                const SizedBox(height: 10),
                Text(
                  context.l10n.bothTargetsJoiningLocked,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
                  context.l10n.yourCommitmentProtected,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.committedAtUnitPrice(
                    formatPrice(price, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.sellerResponseWithinHours(24),
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
                  context.l10n.whatHappensNext,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.sellerResponseOutcomes,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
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
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.l10n.checkingLatestSellerStatus),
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
                context.l10n.refreshSellerResponse,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const GroupRulesScreen(),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.viewCommitmentRules,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GroupRulesScreen extends StatelessWidget {
  const GroupRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              context.l10n.groupRulesTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RuleCard(
            title: context.l10n.twoTargetsOneCommitmentTitle,
            body: context.l10n.twoTargetsRule,
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: context.l10n.whileFormingTitle,
            body: context.l10n.whileFormingRule,
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: context.l10n.afterBothTargetsTitle,
            body: context.l10n.afterBothTargetsRule,
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: context.l10n.priceProtectionFulfilmentTitle,
            body: context.l10n.priceProtectionFulfilmentRule,
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: context.l10n.noMoneyHandledTitle,
            body: context.l10n.noMoneyHandledRule,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.backToMyGroup,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.greenDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              color: BuyingGroupColors.ink,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerConfirmedScreen extends StatelessWidget {
  const SellerConfirmedScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    final seller = promotion?.sellerName ?? context.l10n.sellerNameFallback;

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
              context.l10n.sellerConfirmedHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.sellerConfirmedTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.sellerAcceptedAllUnits(
                    seller,
                    group.targetQuantity,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: DualProgressBar(
              participantsCurrent: group.targetParticipants,
              participantsTarget: group.targetParticipants,
              unitsCurrent: group.targetQuantity,
              unitsTarget: group.targetQuantity,
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.buyerOrdersCreatedAutomatically,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.ordersCreatedNextSteps,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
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
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OrderConfirmedScreen(group: group, promotion: promotion),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.openMyConfirmedOrder,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OrderSummaryScreen(group: group, promotion: promotion),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.viewOrderSummary,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SellerRejectedScreen extends StatelessWidget {
  const SellerRejectedScreen({super.key, required this.group});
  final BuyingGroup group;

  @override
  Widget build(BuildContext context) {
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
              context.l10n.sellerRejectedHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.sellerRejectedHeader,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.red,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.sellerRejectedReason(
                    context.l10n.supplierShortage,
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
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
                  context.l10n.closedNoJoining,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.l10n.plannedTargetPrice(formatPrice(group.unitPrice, context.l10n.dzdCurrency))} ${context.l10n.newGroupFromAvailableDeal}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.findAnotherGroup,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExpiredGroupScreen extends StatelessWidget {
  const ExpiredGroupScreen({super.key, required this.group});
  final BuyingGroup group;

  @override
  Widget build(BuildContext context) {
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
              context.l10n.expiredGroupHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.expiredGroupHeader,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.red,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.expiredGroupSummary(group.name),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: DualProgressBar(
              participantsCurrent: group.activeParticipantCount,
              participantsTarget: group.targetParticipants,
              unitsCurrent: group.committedQuantity,
              unitsTarget: group.targetQuantity,
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.closedNoJoining,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  context.l10n.newGroupFromAvailableDeal,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.backToMyGroups,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CancelledGroupScreen extends StatelessWidget {
  const CancelledGroupScreen({super.key, required this.group});
  final BuyingGroup group;

  @override
  Widget build(BuildContext context) {
    final cancellationSource = switch (group.cancelledBy) {
      GroupCancellationSource.creator => context.l10n.groupCreatorActor,
      GroupCancellationSource.seller => context.l10n.sellerRole,
      null => context.l10n.cancellationSourceNotRecorded,
    };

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
              context.l10n.cancelledGroupHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.cancelledGroupHeader,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.red,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.cancelledGroupReason(cancellationSource),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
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
                  context.l10n.closedNoJoining,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  context.l10n.newGroupFromAvailableDeal,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.backToMyGroups,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderConfirmedScreen extends StatelessWidget {
  const OrderConfirmedScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    final seller = promotion?.sellerName ?? context.l10n.sellerNameFallback;
    final product = promotion?.productName ?? group.name;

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
              context.l10n.orderConfirmedHeader,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.orderConfirmedHeader,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.orderCreatedAfterAcceptance('CD-1048'),
                  style: TextStyle(fontSize: 13, color: BuyingGroupColors.ink),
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
                  context.l10n.productQuantitySummary(product, 2),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.protectedPriceOrderTotals(
                    formatPrice(group.unitPrice, context.l10n.dzdCurrency),
                    formatPrice(group.unitPrice * 2, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.sellerLocationSummary(seller, group.location),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
                  context.l10n.nextPreparing,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.sellerPreparingOrder,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OrderTrackingScreen(group: group, promotion: promotion),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.trackDelivery,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OrderSummaryScreen(group: group, promotion: promotion),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.viewOrderSummary,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({
    super.key,
    required this.group,
    this.promotion,
    this.isPickup = false,
  });

  final BuyingGroup group;
  final SellerPromotion? promotion;
  final bool isPickup;

  @override
  Widget build(BuildContext context) {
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
              isPickup
                  ? context.l10n.pickupTracking
                  : context.l10n.orderTracking,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPickup
                      ? context.l10n.preparingPickupSelected
                      : context.l10n.preparingDeliverySelected,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.orderIdProductQuantity(
                    'CD-1048',
                    promotion?.productName ?? group.name,
                    2,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.protectedTotalAtLocation(
                    formatPrice(group.unitPrice * 2, context.l10n.dzdCurrency),
                    group.location,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (isPickup) ...[
            const SizedBox(height: 12),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.pickupCodeLabel('4826'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BuyingGroupColors.greenDark,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    context.l10n.pickupCodeInstructions,
                    style: TextStyle(
                      fontSize: 12,
                      color: BuyingGroupColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.orderTimeline,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  context.l10n.targetReachedTimeline,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.sellerConfirmedTimeline,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.orderConfirmedTimeline,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.preparingTimeline,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.greenDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.outForDeliveryTimeline,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.completedTimeline,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OrderCompletedScreen(group: group, promotion: promotion),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isPickup
                    ? context.l10n.confirmCollectedComplete
                    : context.l10n.confirmDeliveredComplete,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCompletedScreen extends StatelessWidget {
  const OrderCompletedScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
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
              context.l10n.orderCompleted,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.deliveredCollectedCompleted,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.orderReceiptConfirmed('CD-1048'),
                  style: TextStyle(fontSize: 13, color: BuyingGroupColors.ink),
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
                  context.l10n.yourOrderSummary,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.productUnitPriceSummary(
                    promotion?.productName ?? group.name,
                    2,
                    formatPrice(group.unitPrice, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.totalAndSavings(
                    formatPrice(group.unitPrice * 2, context.l10n.dzdCurrency),
                    formatPrice(
                      (group.originalPrice - group.unitPrice) * 2,
                      context.l10n.dzdCurrency,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.orderRecordNotReceipt,
                  style: TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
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
                  context.l10n.everyStepComplete,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  context.l10n.orderLifecycleCompleteSummary,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    height: 1.5,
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
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.feedbackFormOpened)),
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
                context.l10n.rateProductAndSeller,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.backToMyOrders,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderSummaryScreen extends StatelessWidget {
  const OrderSummaryScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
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
              context.l10n.orderSummaryTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'CoDeal',
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promotion?.productName ?? group.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.sellerGroupNameSummary(
                    promotion?.sellerName ?? context.l10n.sellerNameFallback,
                    group.name,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.orderIdLabel('CD-1048'),
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: DualProgressBar(
              participantsCurrent: group.activeParticipantCount,
              participantsTarget: group.targetParticipants,
              unitsCurrent: group.committedQuantity,
              unitsTarget: group.targetQuantity,
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.protectedOrderPrice,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.unitPriceCalculation(
                    2,
                    formatPrice(group.unitPrice, context.l10n.dzdCurrency),
                    formatPrice(group.unitPrice * 2, context.l10n.dzdCurrency),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.originalAndSavings(
                    formatPrice(
                      group.originalPrice * 2,
                      context.l10n.dzdCurrency,
                    ),
                    formatPrice(
                      (group.originalPrice - group.unitPrice) * 2,
                      context.l10n.dzdCurrency,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.deliveryFreeOrPickup(group.location),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
                  context.l10n.orderCreatedAutomatically,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  context.l10n.orderCreatedPolicy,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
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
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OrderConfirmedScreen(group: group, promotion: promotion),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.viewConfirmedOrder,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const GroupRulesScreen(),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.l10n.groupCommitmentRules,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
