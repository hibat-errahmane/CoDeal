import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';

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
        title: const Text(
          'Group forming',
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
                const Text(
                  'Collecting commitments',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.name} is still forming. The group needs '
                  '${group.targetQuantity} units and '
                  '${group.targetParticipants} participants to reach its goals.',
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
                'Deal: ${promotion!.productName}',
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
          children: const [
            Text(
              'Target reached',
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
                const Text(
                  'Target Reached',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.name} · Both targets satisfied. ${group.targetParticipants} exact participants and ${group.targetQuantity} committed units.',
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
                const Text(
                  'Both targets reached · Joining locked',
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
                  '$price DZD / unit locked',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Current and target: $price DZD/unit',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Final pricing tier · 0 units remaining',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your group total: $total DZD',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'No new members or quantity changes after success.',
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
              child: const Text(
                'View seller response status',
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
              child: const Text(
                'Back to group details',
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
    final seller = promotion?.sellerName ?? 'Verdant Market';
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
          children: const [
            Text(
              'Awaiting seller',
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
                const Text(
                  'Awaiting Seller',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Both targets reached. Joining is locked. $seller is checking stock and fulfilment.',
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
                const Text(
                  'Both targets reached · Joining locked',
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
                const Text(
                  'Your commitment is protected',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Committed at $price DZD / unit',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Seller response due in 24 hours. No response in time releases commitments automatically.',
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
              children: const [
                Text(
                  'What happens next',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Acceptance → Seller Confirmed → buyer orders created automatically. Rejection or no response closes the group and releases commitments.',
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
                  const SnackBar(
                    content: Text('Checking latest seller status...'),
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
              child: const Text(
                'Refresh seller response',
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
              child: const Text(
                'View commitment rules',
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
          children: const [
            Text(
              'Group rules',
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
            title: 'Two targets. One clear commitment.',
            body: 'Success requires EXACT participant capacity and at least the target quantity. Units alone never trigger success.',
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: 'While Forming',
            body: 'Join once per account. Use whole quantities within available stock. Leave with confirmation or change your quantity. If capacity is full but units are short, only existing members can increase quantities.',
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: 'After both targets',
            body: 'Joining and quantity edits lock. Seller acceptance creates buyer orders automatically. Rejection, expiration or cancellation releases commitments.',
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: 'Price protection and fulfilment',
            body: 'Seller edits cannot raise a committed unit price or reduce stock below reserved units. A changed quantity must be reviewed before confirmation. Delivery is optional; pickup remains available.',
          ),
          const SizedBox(height: 12),
          _RuleCard(
            title: 'No money handled by CoDeal',
            body: 'Buyers pay sellers entirely outside CoDeal. Order totals are informational. The 5% commission is theoretical only and never collected revenue.',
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
              child: const Text(
                'Back to my group',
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
    final seller = promotion?.sellerName ?? 'Verdant Market';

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
              'Seller confirmed',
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
                const Text(
                  'Seller Confirmed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$seller accepted all ${group.targetQuantity} units at the agreed price.',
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
              children: const [
                Text(
                  'Buyer orders created automatically',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Orders created for all committed participants.\nNext: Order Confirmed, then Preparing.\nCoDeal never handles buyer or seller funds.',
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
              child: const Text(
                'Open my confirmed order',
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
              child: const Text(
                'View order summary',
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
          children: const [
            Text(
              'Seller rejected',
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
              children: const [
                Text(
                  'Seller rejected',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.red,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'The seller could not fulfil the requested stock. Reason: supplier shortage. Commitments released; no orders created. This group is closed.',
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
                const Text(
                  'Closed · No joining',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Planned target price: ${group.unitPrice} DZD/unit. Start a new group from an available deal; do not restart this closed group.',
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
              child: const Text(
                'Find another group',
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
          children: const [
            Text(
              'Expired',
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
                const Text(
                  'Expired',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.red,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${group.name} · Deadline passed before both targets were reached. All commitments released. Closed groups cannot be joined.',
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
              children: const [
                Text(
                  'Closed · No joining',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Start a new group from an available deal; do not restart this closed group.',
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
              child: const Text(
                'Back to my groups',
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
      GroupCancellationSource.creator => 'the group creator',
      GroupCancellationSource.seller => 'the seller',
      null => 'not recorded',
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
          children: const [
            Text(
              'Cancelled',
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
                  'Cancelled',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.red,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Cancelled by $cancellationSource. All reservations released. No buyer orders were created. This group is closed.',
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
              children: const [
                Text(
                  'Closed · No joining',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Start a new group from an available deal; do not restart this closed group.',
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
              child: const Text(
                'Back to my groups',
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
    final seller = promotion?.sellerName ?? 'Verdant Market';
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
          children: const [
            Text(
              'Order confirmed',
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
              children: const [
                Text(
                  'Order Confirmed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'CD-1048 · Created automatically after seller acceptance. No checkout or payment step.',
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
                  '$product · 2 units',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Protected unit price ${group.unitPrice} DZD · Order total ${group.unitPrice * 2} DZD · Free delivery',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Seller: $seller · ${group.location}',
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
              children: const [
                Text(
                  'Next: Preparing',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your seller is preparing your order. You will receive an update when it is ready for delivery or pickup.',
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
              child: const Text(
                'Track delivery',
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
              child: const Text(
                'View order summary',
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
              isPickup ? 'Pickup tracking' : 'Order tracking',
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
                      ? 'Preparing · Pickup selected'
                      : 'Preparing · Delivery selected',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'CD-1048 · ${promotion?.productName ?? group.name} · 2 units',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Protected total ${group.unitPrice * 2} DZD · ${group.location}',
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
                children: const [
                  Text(
                    'Pickup code · 4826',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BuyingGroupColors.greenDark,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Share this code only at handover. Collect within the agreed seller opening hours.',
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
              children: const [
                Text(
                  'Order timeline',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '✓ Target Reached · Both targets satisfied',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '✓ Seller Confirmed · Stock reserved',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '✓ Order Confirmed · Created automatically',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '● Preparing · Seller packing units',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.greenDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '○ Out for delivery / Ready for collection',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '○ Completed · After receipt confirmation',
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
                    ? 'Confirm collected and complete'
                    : 'Confirm delivered and complete',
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
          children: const [
            Text(
              'Order completed',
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
              children: const [
                Text(
                  'Delivered / Collected → Completed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'CD-1048 · Receipt confirmed. Your order is complete.',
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
                const Text(
                  'Your order summary',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${promotion?.productName ?? group.name} · 2 x ${group.unitPrice} DZD',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total ${group.unitPrice * 2} DZD · Saved ${(group.originalPrice - group.unitPrice) * 2} DZD',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.green,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'This is an order record, not a payment receipt.',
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
              children: const [
                Text(
                  'Every step complete',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '✓ Forming → Target Reached\n✓ Awaiting Seller → Seller Confirmed\n✓ Order Confirmed → Preparing\n✓ Delivered/Collected → Completed',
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
                  const SnackBar(content: Text('Feedback form opened.')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Rate product and seller',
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
              child: const Text(
                'Back to my orders',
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
          children: const [
            Text(
              'Order summary',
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
                  '${promotion?.sellerName ?? 'Verdant Market'} · ${group.name}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Order CD-1048',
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
                const Text(
                  'Your protected order price',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '2 units × ${group.unitPrice} DZD = ${group.unitPrice * 2} DZD',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Original: ${group.originalPrice * 2} DZD · Savings: ${(group.originalPrice - group.unitPrice) * 2} DZD',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Delivery: free, or pickup in ${group.location}',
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
              children: const [
                Text(
                  'Order created automatically',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Seller acceptance creates one order per buyer. CoDeal never processes payments. Buyers pay sellers outside CoDeal.',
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
              child: const Text(
                'View confirmed order',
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
              child: const Text(
                'Group commitment rules',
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
