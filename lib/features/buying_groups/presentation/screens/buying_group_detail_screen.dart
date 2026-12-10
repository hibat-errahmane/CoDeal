import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_dialogs.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_chat_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_status_screens.dart';
import 'package:codeal/features/buying_groups/presentation/screens/invite_group_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/join_group_screen.dart';

class BuyingGroupDetailScreen extends StatefulWidget {
  const BuyingGroupDetailScreen({
    super.key,
    required this.groupId,
    this.isSellerView = false,
  });

  final String groupId;
  final bool isSellerView;

  @override
  State<BuyingGroupDetailScreen> createState() =>
      _BuyingGroupDetailScreenState();
}

class _BuyingGroupDetailScreenState extends State<BuyingGroupDetailScreen> {
  Timer? _statusRefreshTimer;
  bool _dismissedBanner = false;

  @override
  void initState() {
    super.initState();
    _statusRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _statusRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _showLeaveDialog(
    BuyingGroup group,
    GroupParticipant userMembership,
  ) async {
    final confirmed = await LeaveGroupConfirmationDialog.show(
      context,
      group: group,
      userQuantity: userMembership.quantity,
      onConfirmLeave: () async {
        final repo = context.read<BuyingGroupCubit>();
        try {
          await repo.leaveGroup(
            groupId: group.id,
            quantity: userMembership.quantity,
          );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Left group and released committed units.'),
              backgroundColor: BuyingGroupColors.green,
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
        }
      },
    );
    if (confirmed == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _showCancelGroupDialog(BuyingGroup group) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this group?'),
        content: const Text(
          'This will close the group for everyone. Only the group creator or '
          'the promotion seller can cancel it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep group'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel group'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repo = context.read<BuyingGroupCubit>();
    try {
      final cancelledGroup = await repo.cancelGroup(groupId: group.id);
      if (!mounted) return;
      final cancelledBy =
          cancelledGroup.cancelledBy == GroupCancellationSource.creator
          ? 'creator'
          : 'seller';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Group cancelled by the $cancelledBy.'),
          backgroundColor: BuyingGroupColors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
    }
  }

  Future<void> _showIncreaseDialog(
    BuyingGroup group,
    GroupParticipant userMembership,
  ) async {
    final repo = context.read<BuyingGroupCubit>();
    final maxAdditionalQuantity = repo.maxJoinQuantity(group.id);
    if (maxAdditionalQuantity < 1) return;
    final additionalQuantity = maxAdditionalQuantity >= 2
        ? 2
        : maxAdditionalQuantity;
    final confirmed = await IncreaseQuantityDialog.show(
      context,
      group: group,
      userCurrentQuantity: userMembership.quantity,
      additionalQuantity: additionalQuantity,
      onConfirmIncrease: () async {
        try {
          await repo.joinGroup(groupId: group.id, quantity: additionalQuantity);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Your commitment has been increased.'),
              backgroundColor: BuyingGroupColors.green,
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
        }
      },
    );
    if (confirmed == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<BuyingGroupCubit>();
    final promoRepo = context.watch<SellerPromotionRepository>();
    final group = groups.findById(widget.groupId);

    if (group == null) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(title: const Text('Group details')),
        body: const Center(child: Text('Buying group not found.')),
      );
    }

    final promotion = promoRepo.findById(group.promotionId);
    final status = group.statusAt(groups.currentTime);
    final ownMembership = group.participantFor(groups.currentActor.id);
    final phase = group.currentPhase(groups.currentTime);
    final isMember =
        !widget.isSellerView &&
        ownMembership != null &&
        ownMembership.status == ParticipantStatus.active;
    final canLeave =
        isMember &&
        const {
          GroupLifecyclePhase.forming,
          GroupLifecyclePhase.targetReached,
          GroupLifecyclePhase.awaitingSeller,
        }.contains(phase);
    final maxAdditionalQuantity = groups.maxJoinQuantity(group.id);
    final increaseBy = maxAdditionalQuantity >= 2 ? 2 : maxAdditionalQuantity;
    final canIncrease =
        isMember &&
        status == BuyingGroupStatus.open &&
        phase == GroupLifecyclePhase.forming &&
        maxAdditionalQuantity > 0;
    final canJoin =
        !widget.isSellerView &&
        !isMember &&
        status == BuyingGroupStatus.open &&
        phase == GroupLifecyclePhase.forming &&
        maxAdditionalQuantity > 0;
    final canCancelGroup =
        (group.creatorId == groups.currentActor.id ||
            promotion?.sellerId == groups.currentActor.id) &&
        group.canBeCancelledAt(groups.currentTime);

    final unitPrice = group.unitPrice;
    final originalPrice = group.originalPrice;
    final savings = (originalPrice - unitPrice).clamp(0, originalPrice);
    final groupSubtotal = group.committedQuantity * unitPrice;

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
              'Group details',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              widget.isSellerView
                  ? 'Back to Seller Groups'
                  : 'Back to My Groups',
              style: TextStyle(color: BuyingGroupColors.muted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, color: BuyingGroupColors.ink),
            onSelected: (val) {
              if (val == 'rules') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GroupRulesScreen(),
                  ),
                );
              } else if (val == 'chat') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GroupChatScreen(
                      group: group,
                      promotion: promotion,
                    ),
                  ),
                );
              } else if (val == 'invite') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        InviteGroupScreen(group: group, promotion: promotion),
                  ),
                );
              } else if (val == 'connection') {
                ConnectionLostDialog.show(
                  context,
                  onRetry: () => setState(() {}),
                );
              } else if (val == 'status') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => groupLifecycleScreenFor(
                      group,
                      groups.currentTime,
                      promotion: promotion,
                    ),
                  ),
                );
              } else if (val == 'cancel') {
                _showCancelGroupDialog(group);
              }
            },
            itemBuilder: (_) => [
              if (!widget.isSellerView)
                const PopupMenuItem(
                  value: 'invite',
                  child: Text('Invite Friends'),
                ),
              if (isMember)
                const PopupMenuItem(
                  value: 'chat',
                  child: Text('Open Group Chat'),
                ),
              const PopupMenuItem(
                value: 'rules',
                child: Text('Group Commitment Rules'),
              ),
              const PopupMenuItem(
                value: 'status',
                child: Text('Group Lifecycle Status'),
              ),
              if (canCancelGroup)
                const PopupMenuItem(
                  value: 'cancel',
                  child: Text('Cancel group'),
                ),
              const PopupMenuItem(
                value: 'connection',
                child: Text('Connection Help'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Banner
          if (isMember && !_dismissedBanner)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: BuyingGroupColors.greenTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BuyingGroupColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: BuyingGroupColors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You\'re in! Welcome to ${group.name}. ${groups.currentActor.name} is included in the totals below.',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: BuyingGroupColors.greenDark,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 16,
                      color: BuyingGroupColors.muted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => setState(() => _dismissedBanner = true),
                  ),
                ],
              ),
            ),

          // Lifecycle step banner
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status == BuyingGroupStatus.targetReached
                      ? 'Target Reached · Both goals met'
                      : status == BuyingGroupStatus.expired
                      ? 'Expired · Commitments released'
                      : status == BuyingGroupStatus.cancelled
                      ? 'Cancelled · Group closed'
                      : '1 Forming · current step',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Target Reached → Awaiting Seller → Seller Confirmed → Order Confirmed → Preparing → Delivered/Collected → Completed',
                  style: TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'If either target is missing at the deadline, the group expires. Seller rejection releases commitments.',
                  style: TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Product Card
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image(
                        image: promotionImageProvider(promotion?.image ?? ''),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 56,
                          height: 56,
                          color: BuyingGroupColors.greenTint,
                          child: const Icon(
                            Icons.headphones,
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
                            promotion?.productName ?? group.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                          Text(
                            '${promotion?.sellerName ?? 'Verdant Market'} ✓',
                            style: const TextStyle(
                              fontSize: 12,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '$unitPrice DZD / unit',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: BuyingGroupColors.greenDark,
                                ),
                              ),
                              if (savings > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: BuyingGroupColors.greenTint,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Save $savings DZD/unit',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: BuyingGroupColors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  group.deliveryAvailable
                      ? 'Delivery available · pickup at ${group.location}.'
                      : 'Pickup only · collect at ${group.location}.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                GroupDeadlineLabel(deadline: group.deadline),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Group Info & Progress Card
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.isSellerView
                          ? 'Seller group details'
                          : isMember
                          ? 'Joined group'
                          : 'Available group',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.green,
                      ),
                    ),
                    GroupStatusBadge(status: status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Created by ${group.creatorName} · ${group.location}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 12),

                // Large units committed display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${group.committedQuantity} / ${group.targetQuantity} units committed',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.greenDark,
                      ),
                    ),
                    if (isMember)
                      Text(
                        '${groups.currentActor.name} (you)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BuyingGroupColors.green,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Dual progress bars
                DualProgressBar(
                  participantsCurrent: group.activeParticipantCount,
                  participantsTarget: group.targetParticipants,
                  unitsCurrent: group.committedQuantity,
                  unitsTarget: group.targetQuantity,
                ),
                const SizedBox(height: 10),

                Text(
                  'Current tier: $unitPrice DZD · Target tier: $unitPrice DZD · Total: $groupSubtotal DZD',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                if (group.isCapacityFull &&
                    group.committedQuantity < group.targetQuantity) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: BuyingGroupColors.greenTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Capacity full - ${group.activeParticipantCount}/${group.targetParticipants} participants. ${group.committedQuantity}/${group.targetQuantity} units committed. ${group.targetQuantity - group.committedQuantity} units still needed. New joining is closed. Existing members may increase quantities.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.greenDark,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Actions for Member or Non-Member
          if (canIncrease || canLeave) ...[
            SurfaceCard(
              child: Column(
                children: [
                  if (canIncrease)
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () =>
                            _showIncreaseDialog(group, ownMembership),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BuyingGroupColors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Increase my quantity · add $increaseBy units',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  if (canIncrease && canLeave) const SizedBox(height: 8),
                  if (canLeave)
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => _showLeaveDialog(group, ownMembership),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: BuyingGroupColors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Leave group...',
                          style: TextStyle(
                            color: BuyingGroupColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ] else if (canJoin) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        JoinGroupScreen(group: group, promotion: promotion),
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
                  'Join Group',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Share & Chat navigation buttons
          if (!widget.isSellerView)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => InviteGroupScreen(
                            group: group,
                            promotion: promotion,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.share, size: 16),
                      label: const Text(
                        'Share Group',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BuyingGroupColors.greenDark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
                if (canLeave) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GroupChatScreen(
                              group: group,
                              promotion: promotion,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline, size: 16),
                        label: const Text(
                          'Open Chat',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: BuyingGroupColors.green,
                          ),
                          foregroundColor: BuyingGroupColors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 16),

          // Group members section
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Group members',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      '${group.activeParticipantCount} participants · capacity ${group.targetParticipants}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final p in group.activeParticipants)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: BuyingGroupColors.greenTint,
                          child: Text(
                            p.userName.isNotEmpty
                                ? p.userName.substring(0, 1).toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: BuyingGroupColors.greenDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.userName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: p.userId == groups.currentActor.id
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: BuyingGroupColors.ink,
                                ),
                              ),
                              Text(
                                p.isCreator
                                    ? 'Group creator · ${p.quantity} units'
                                    : '${p.quantity} units · ${p.quantity * unitPrice} DZD',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: BuyingGroupColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (p.isCreator)
                          const Icon(
                            Icons.emoji_events_outlined,
                            size: 18,
                            color: BuyingGroupColors.amber,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Footer note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: BuyingGroupColors.canvas,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: BuyingGroupColors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.isSellerView
                        ? 'Review buyer commitments and pricing. Accepting the group creates buyer orders; buyers settle outside CoDeal.'
                        : 'Your committed price is protected. Seller acceptance automatically creates orders. Buyers settle outside CoDeal.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: BuyingGroupColors.muted,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (canLeave) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => _showLeaveDialog(group, ownMembership),
                child: const Text(
                  'Leave group...',
                  style: TextStyle(
                    color: BuyingGroupColors.muted,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
          if (canCancelGroup) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showCancelGroupDialog(group),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel group'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: BuyingGroupColors.red,
                  side: const BorderSide(color: BuyingGroupColors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
