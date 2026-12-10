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
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';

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
            SnackBar(
              content: Text(context.l10n.leftGroupSuccess),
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
        title: Text(dialogContext.l10n.cancelGroupQuestion),
        content: Text(dialogContext.l10n.cancelGroupExplanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.keepGroup),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.cancelGroupAction),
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
          ? context.l10n.groupCreatorActor
          : context.l10n.sellerRole;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.groupCancelledBy(cancelledBy)),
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
            SnackBar(
              content: Text(context.l10n.commitmentIncreaseSuccess),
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
        appBar: AppBar(title: Text(context.l10n.groupDetails)),
        body: Center(child: Text(context.l10n.groupNotFound)),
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
              context.l10n.groupDetails,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              widget.isSellerView
                  ? context.l10n.backToSellerGroups
                  : context.l10n.backToMyGroups,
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
                    builder: (_) =>
                        GroupChatScreen(group: group, promotion: promotion),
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
                PopupMenuItem(
                  value: 'invite',
                  child: Text(context.l10n.inviteFriends),
                ),
              if (isMember)
                PopupMenuItem(
                  value: 'chat',
                  child: Text(context.l10n.openGroupChat),
                ),
              PopupMenuItem(
                value: 'rules',
                child: Text(context.l10n.groupCommitmentRules),
              ),
              PopupMenuItem(
                value: 'status',
                child: Text(context.l10n.groupLifecycleStatus),
              ),
              if (canCancelGroup)
                PopupMenuItem(
                  value: 'cancel',
                  child: Text(context.l10n.cancelGroupAction),
                ),
              PopupMenuItem(
                value: 'connection',
                child: Text(context.l10n.connectionHelp),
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
                      context.l10n.joinedGroupWelcome(
                        group.name,
                        groups.currentActor.name,
                      ),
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
                      ? context.l10n.targetReachedBothGoalsMet
                      : status == BuyingGroupStatus.expired
                      ? context.l10n.expiredCommitmentsReleased
                      : status == BuyingGroupStatus.cancelled
                      ? context.l10n.cancelledGroupClosed
                      : context.l10n.formingCurrentStep,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.groupLifecycleStages,
                  style: TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.groupDeadlinePolicy,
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
                            '${promotion?.sellerName ?? context.l10n.sellerNameFallback} ✓',
                            style: const TextStyle(
                              fontSize: 12,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                formatPrice(
                                  unitPrice,
                                  context.l10n.dzdCurrency,
                                ),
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
                                    context.l10n.saveAmountPerUnit(
                                      formatPrice(
                                        savings,
                                        context.l10n.dzdCurrency,
                                      ),
                                    ),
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
                      ? context.l10n.deliveryAtLocation(group.location)
                      : context.l10n.pickupAtLocation(group.location),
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
                          ? context.l10n.sellerGroupDetails
                          : isMember
                          ? context.l10n.joinedGroup
                          : context.l10n.availableGroup,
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
                  context.l10n.createdByAtLocation(
                    group.creatorName,
                    group.location,
                  ),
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
                      context.l10n.committedUnitsOfTarget(
                        group.committedQuantity,
                        group.targetQuantity,
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.greenDark,
                      ),
                    ),
                    if (isMember)
                      Text(
                        context.l10n.currentUserName(groups.currentActor.name),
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
                  context.l10n.groupPriceSummary(
                    formatPrice(unitPrice, context.l10n.dzdCurrency),
                    formatPrice(unitPrice, context.l10n.dzdCurrency),
                    formatPrice(groupSubtotal, context.l10n.dzdCurrency),
                  ),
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
                      context.l10n.capacityFullJoiningClosed(
                        group.activeParticipantCount,
                        group.targetParticipants,
                        group.committedQuantity,
                        group.targetQuantity,
                        group.targetQuantity - group.committedQuantity,
                      ),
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
                          context.l10n.increaseMyQuantityAction(increaseBy),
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
                        child: Text(
                          context.l10n.leaveGroupAction,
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
                child: Text(
                  context.l10n.joinGroup,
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
                      label: Text(
                        context.l10n.shareGroup,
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
                        label: Text(
                          context.l10n.openChatAction,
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
                    Text(
                      context.l10n.groupMembers,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      context.l10n.groupParticipantCapacity(
                        group.activeParticipantCount,
                        group.targetParticipants,
                      ),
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
                                    ? context.l10n.groupCreatorQuantity(
                                        p.quantity,
                                      )
                                    : context.l10n.quantityPrice(
                                        p.quantity,
                                        formatPrice(
                                          p.quantity * unitPrice,
                                          context.l10n.dzdCurrency,
                                        ),
                                      ),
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
                        ? context.l10n.reviewBuyerCommitmentsNote
                        : context.l10n.protectedPriceAcceptanceNote,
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
                child: Text(
                  context.l10n.leaveGroupAction,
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
                label: Text(context.l10n.cancelGroupAction),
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
