import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_group_detail_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_chat_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_orders_screens.dart';
import 'package:codeal/l10n/l10n.dart';

class SellerGroupsScreen extends StatefulWidget {
  const SellerGroupsScreen({
    super.key,
    this.embedded = false,
    this.sellerId,
    this.initialPromotionId,
  });

  final bool embedded;
  final String? sellerId;
  final String? initialPromotionId;

  @override
  State<SellerGroupsScreen> createState() => _SellerGroupsScreenState();
}

class _SellerGroupsScreenState extends State<SellerGroupsScreen> {
  String _searchQuery = '';
  String _filter = 'All';
  String? _selectedPromoId;

  @override
  void initState() {
    super.initState();
    _selectedPromoId = widget.initialPromotionId;
  }

  @override
  Widget build(BuildContext context) {
    final promoRepo = context.watch<SellerPromotionRepository>();
    final groupRepo = context.watch<BuyingGroupCubit>();
    final profile = promoRepo.businessProfile;
    final sellerId = widget.sellerId ?? profile.sellerId;
    final sellerPromos = promoRepo.promotionsForSeller(sellerId);
    final promoIds = sellerPromos.map((p) => p.id).toSet();
    final now = groupRepo.currentTime;

    final allSellerGroups = groupRepo.groups
        .where((g) => promoIds.contains(g.promotionId))
        .toList();

    final formingCount = allSellerGroups
        .where((g) => g.currentPhase(now) == GroupLifecyclePhase.forming)
        .length;
    final completedCount = allSellerGroups.where((g) {
      final phase = g.currentPhase(now);
      return phase == GroupLifecyclePhase.completed ||
          phase == GroupLifecyclePhase.preparing ||
          phase == GroupLifecyclePhase.orderConfirmed ||
          phase == GroupLifecyclePhase.sellerConfirmed ||
          phase == GroupLifecyclePhase.targetReached ||
          phase == GroupLifecyclePhase.awaitingSeller;
    }).length;
    final totalBuyers = allSellerGroups.fold<int>(
      0,
      (sum, g) => sum + g.activeParticipantCount,
    );

    final filtered = allSellerGroups.where((g) {
      if (_selectedPromoId != null && g.promotionId != _selectedPromoId) {
        return false;
      }
      final promo = promoRepo.findById(g.promotionId);
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchName = g.name.toLowerCase().contains(q);
        final matchPromo = (promo?.productName ?? '').toLowerCase().contains(q);
        if (!matchName && !matchPromo) return false;
      }
      final phase = g.currentPhase(now);
      switch (_filter) {
        case 'Forming':
          return phase == GroupLifecyclePhase.forming;
        case 'Completed':
          return phase == GroupLifecyclePhase.completed ||
              phase == GroupLifecyclePhase.preparing ||
              phase == GroupLifecyclePhase.orderConfirmed ||
              phase == GroupLifecyclePhase.sellerConfirmed ||
              phase == GroupLifecyclePhase.targetReached ||
              phase == GroupLifecyclePhase.awaitingSeller;
        case 'All':
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Groups',
                    style: TextStyle(
                      color: BuyingGroupColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'SELLER WORKSPACE',
                    style: TextStyle(
                      color: BuyingGroupColors.green,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none,
                    color: BuyingGroupColors.ink,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          if (groupRepo.isLoading || promoRepo.isLoading)
            const LinearProgressIndicator(),
          const Text(
            'Community in motion.',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${allSellerGroups.length} groups · $totalBuyers participating buyers · ${sellerPromos.length} promotions',
            style: const TextStyle(
              fontSize: 12,
              color: BuyingGroupColors.muted,
            ),
          ),
          const SizedBox(height: 14),

          TextField(
            decoration: InputDecoration(
              hintText: 'Search groups or promotions',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: BuyingGroupColors.muted,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 20,
                color: BuyingGroupColors.muted,
              ),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: BuyingGroupColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: BuyingGroupColors.border),
              ),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  [
                    ('All', allSellerGroups.length),
                    ('Forming', formingCount),
                    ('Completed', completedCount),
                  ].map((item) {
                    final selected = _filter == item.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          '${item.$1} · ${item.$2}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selected,
                        selectedColor: BuyingGroupColors.greenDark,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : BuyingGroupColors.ink,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: selected
                              ? BuyingGroupColors.greenDark
                              : BuyingGroupColors.border,
                        ),
                        onSelected: (_) => setState(() => _filter = item.$1),
                      ),
                    );
                  }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String?>(
            initialValue: _selectedPromoId,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: BuyingGroupColors.border),
              ),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(
                  sellerPromos.isEmpty
                      ? 'All promotions'
                      : 'All ${sellerPromos.first.sellerName} promotions',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              for (final p in sellerPromos)
                DropdownMenuItem<String?>(
                  value: p.id,
                  child: Text(
                    p.productName,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _selectedPromoId = v),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: BuyingGroupColors.amberTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'New today · Buyer-created groups forming across your deals',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: BuyingGroupColors.amber,
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (filtered.isEmpty)
            const SurfaceCard(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No groups match your current filter.',
                    style: TextStyle(
                      color: BuyingGroupColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final group in filtered) ...[
              _buildSellerGroupCard(
                context,
                group: group,
                promotion: promoRepo.findById(group.promotionId),
                now: now,
              ),
              const SizedBox(height: 12),
            ],

          const Center(
            child: Text(
              'Members and committed units are counted separately. Each group belongs to one of your promotions.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: BuyingGroupColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerGroupCard(
    BuildContext context, {
    required BuyingGroup group,
    required SellerPromotion? promotion,
    required DateTime now,
  }) {
    final phase = group.currentPhase(now);
    final isActionableApproval =
        phase == GroupLifecyclePhase.awaitingSeller ||
        phase == GroupLifecyclePhase.targetReached;
    final isOrderPhase =
        phase == GroupLifecyclePhase.sellerConfirmed ||
        phase == GroupLifecyclePhase.orderConfirmed ||
        phase == GroupLifecyclePhase.preparing ||
        phase == GroupLifecyclePhase.delivered ||
        phase == GroupLifecyclePhase.completed;

    final badgeLabel = switch (phase) {
      GroupLifecyclePhase.awaitingSeller => 'Awaiting Seller',
      GroupLifecyclePhase.completed => 'Completed',
      GroupLifecyclePhase.preparing => 'Preparing',
      GroupLifecyclePhase.sellerConfirmed => 'Confirmed',
      GroupLifecyclePhase.orderConfirmed => 'Order Confirmed',
      GroupLifecyclePhase.sellerRejected => 'Rejected',
      _ => null,
    };

    return SurfaceCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => isActionableApproval
                ? SellerApproveGroupScreen(groupId: group.id)
                : isOrderPhase
                ? SellerPrepareOrderScreen(groupId: group.id)
                : BuyingGroupDetailScreen(
                    groupId: group.id,
                    isSellerView: true,
                  ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      'Created by ${group.creatorName}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              GroupStatusBadge(status: group.statusAt(now), label: badgeLabel),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image(
                  image: promotionImageProvider(promotion?.image ?? ''),
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 40,
                    height: 40,
                    color: BuyingGroupColors.greenTint,
                    child: const Icon(
                      Icons.shopping_bag,
                      size: 18,
                      color: BuyingGroupColors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  promotion?.productName ?? group.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${group.activeParticipantCount} members · ${group.committedQuantity}/${group.targetQuantity} units',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.greenDark,
                ),
              ),
              Text(
                group.committedQuantity >= group.targetQuantity
                    ? 'Target reached'
                    : '${group.targetQuantity - group.committedQuantity} units left',
                style: const TextStyle(
                  fontSize: 11,
                  color: BuyingGroupColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (group.deadline != null) ...[
            GroupDeadlineLabel(deadline: group.deadline),
            const SizedBox(height: 4),
          ],
          const Text(
            'Buyer-created',
            style: TextStyle(fontSize: 11, color: BuyingGroupColors.muted),
          ),
          const SizedBox(height: 10),
          DualProgressBar(
            participantsCurrent: group.activeParticipantCount,
            participantsTarget: group.targetParticipants,
            unitsCurrent: group.committedQuantity,
            unitsTarget: group.targetQuantity,
          ),
          const SizedBox(height: 10),
          Text(
            'Current ${group.unitPrice} · Target ${promotion?.lowestPrice ?? group.unitPrice} DZD/unit',
            style: const TextStyle(
              fontSize: 11,
              color: BuyingGroupColors.muted,
            ),
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isActionableApproval
                    ? 'Approve or reject group'
                    : isOrderPhase
                    ? 'Prepare order'
                    : 'Manage group',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.green,
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                size: 16,
                color: BuyingGroupColors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SellerMessagesScreen extends StatelessWidget {
  const SellerMessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.messagesTitle,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: const TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.groupConversations,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.groupConversationsSubtitle,
            style: const TextStyle(
              fontSize: 12,
              color: BuyingGroupColors.muted,
            ),
          ),
          const SizedBox(height: 16),
          if (sellerGroups.isEmpty)
            SurfaceCard(
              child: Text(
                l10n.noActiveGroupChats,
                style: const TextStyle(color: BuyingGroupColors.muted),
              ),
            )
          else
            for (final group in sellerGroups) ...[
              Builder(
                builder: (context) {
                  final promo = promoRepo.findById(group.promotionId);
                  final chatSubtitle =
                      '${group.activeParticipantCount} participants · '
                      '${group.committedQuantity}/${group.targetQuantity} units';
                  return SurfaceCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            GroupChatScreen(group: group, promotion: promo),
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image(
                            image: promotionImageProvider(promo?.image ?? ''),
                            width: 46,
                            height: 46,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 46,
                              height: 46,
                              color: BuyingGroupColors.greenTint,
                              child: const Icon(
                                Icons.chat_bubble_outline,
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
                                group.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: BuyingGroupColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                chatSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: BuyingGroupColors.muted,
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
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
