import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_group_detail_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/create_buying_group_screen.dart';
import 'package:codeal/features/buyer/presentation/screens/publish_buyer_request_screen.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';

class BuyingGroupsScreen extends StatefulWidget {
  const BuyingGroupsScreen({
    super.key,
    this.initialFilter = 'Active',
    this.showBackButton = false,
    this.promotionId,
  });

  final String initialFilter;
  final bool showBackButton;
  final String? promotionId;

  @override
  State<BuyingGroupsScreen> createState() => _BuyingGroupsScreenState();
}

class _BuyingGroupsScreenState extends State<BuyingGroupsScreen> {
  static const _filters = [
    'Active',
    'Completed',
    'Nearly',
    'Expired',
    'Cancelled',
  ];

  Timer? _statusRefreshTimer;
  late String _activeFilter;
  int _scopeTab = 0; // 0: My Groups, 1: Community Deals

  @override
  void initState() {
    super.initState();
    _activeFilter = _normalizeFilter(widget.initialFilter);
    _statusRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(covariant BuyingGroupsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _activeFilter = _normalizeFilter(widget.initialFilter);
    }
  }

  String _normalizeFilter(String filter) =>
      _filters.contains(filter) ? filter : _filters.first;

  @override
  void dispose() {
    _statusRefreshTimer?.cancel();
    super.dispose();
  }

  String _filterLabel(AppLocalizations l10n, String filter) {
    return switch (filter) {
      'Completed' => l10n.filterCompleted,
      'Nearly' => l10n.filterNearly,
      'Expired' => l10n.filterExpired,
      'Cancelled' => l10n.filterCancelled,
      _ => l10n.filterActive,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repository = context.watch<BuyingGroupCubit>();
    final promotions = context.watch<SellerPromotionRepository>();
    final allGroups = repository.groups;
    final now = repository.currentTime;
    final currentUserId = repository.currentActor.id;
    final myGroups = allGroups
        .where((group) => group.participantFor(currentUserId) != null)
        .toList(growable: false);
    final promotionGroups = allGroups
        .where((group) => group.promotionId == widget.promotionId)
        .toList(growable: false);
    final groupsForView = widget.promotionId == null
        ? (_scopeTab == 0 ? myGroups : allGroups)
        : promotionGroups;
    final communityDeals = widget.promotionId == null
        ? allGroups
        : promotionGroups;
    final communityDealsForming = communityDeals
        .where((group) => group.statusAt(now) == BuyingGroupStatus.open)
        .length;
    final isLoading = repository.isLoading || promotions.isLoading;
    final groupLoadError = repository.loadError;
    final promotionLoadError = promotions.loadError;
    final hasLoadError = groupLoadError != null || promotionLoadError != null;

    final filteredGroups = groupsForView.where((group) {
      final status = group.statusAt(now);
      switch (_activeFilter) {
        case 'Completed':
          return status == BuyingGroupStatus.targetReached;
        case 'Nearly':
          return status == BuyingGroupStatus.open &&
              group.committedQuantity >= group.targetQuantity * 0.8;
        case 'Expired':
          return status == BuyingGroupStatus.expired;
        case 'Cancelled':
          return status == BuyingGroupStatus.cancelled;
        case 'Active':
        default:
          return status == BuyingGroupStatus.open;
      }
    }).toList();

    final showEmptyState =
        !isLoading && !hasLoadError && filteredGroups.isEmpty;

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: BuyingGroupColors.ink,
                ),
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).maybePop(),
              )
            : null,
        title: Text(
          l10n.buyingGroupsTitle,
          style: const TextStyle(
            color: BuyingGroupColors.ink,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: BuyingGroupColors.ink,
            ),
            onPressed: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.noNewNotifications)));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                CreateBuyingGroupScreen(initialPromotionId: widget.promotionId),
          ),
        ),
        backgroundColor: BuyingGroupColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.group_add_outlined),
        label: Text(
          l10n.createGroup,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (isLoading) const LinearProgressIndicator(),
          // Header section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.groupsTagline,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.promotionId == null
                    ? '${myGroups.length} groups joined by ${repository.currentActor.name} · $communityDealsForming community deals forming'
                    : '${promotionGroups.length} groups for this promotion · $communityDealsForming forming',
                style: const TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (widget.promotionId == null) ...[
            Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EDE9),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _scopeTab = 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _scopeTab == 0
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: _scopeTab == 0
                              ? const [
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.myGroupsTabCount(myGroups.length),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _scopeTab == 0
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _scopeTab == 0
                                ? BuyingGroupColors.greenDark
                                : BuyingGroupColors.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _scopeTab = 1),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _scopeTab == 1
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: _scopeTab == 1
                              ? const [
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.communityDealsTabCount(communityDealsForming),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _scopeTab == 1
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _scopeTab == 1
                                ? BuyingGroupColors.greenDark
                                : BuyingGroupColors.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Publish buyer request button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PublishBuyerRequestScreen(),
                ),
              ),
              icon: const Icon(Icons.campaign_outlined, size: 20),
              label: Text(
                l10n.publishBuyerRequest,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((filter) {
                final isSelected = _activeFilter == filter;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(
                      _filterLabel(l10n, filter),
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: isSelected,
                    selectedColor: BuyingGroupColors.greenDark,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : BuyingGroupColors.ink,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? BuyingGroupColors.greenDark
                          : BuyingGroupColors.border,
                    ),
                    onSelected: (_) => setState(() => _activeFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Groups list or empty state
          if (showEmptyState)
            SurfaceCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 16,
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.folder_open,
                      size: 44,
                      color: BuyingGroupColors.muted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.promotionId == null
                          ? (_scopeTab == 0
                                ? l10n.noMyGroupsTitle(
                                    _filterLabel(l10n, _activeFilter),
                                  )
                                : l10n.noCommunityGroupsTitle(
                                    _filterLabel(l10n, _activeFilter),
                                  ))
                          : l10n.noPromoGroupsTitle(
                              _filterLabel(l10n, _activeFilter),
                            ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.promotionId == null && _scopeTab == 0
                          ? l10n.noMyGroupsSubtitle
                          : l10n.noGroupsSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: BuyingGroupColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    if (widget.promotionId == null && _scopeTab == 0) ...[
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => setState(() => _scopeTab = 1),
                        icon: const Icon(Icons.explore_outlined, size: 18),
                        label: Text(l10n.exploreCommunityDeals),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BuyingGroupColors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else if (filteredGroups.isNotEmpty)
            for (final group in filteredGroups) ...[
              _buildFigmaGroupCard(
                context,
                group: group,
                promotion: promotions.findById(group.promotionId),
                status: group.statusAt(now),
                currentUserId: currentUserId,
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => BuyingGroupDetailScreen(groupId: group.id),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

          const SizedBox(height: 10),

          // Tip banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: BuyingGroupColors.greenTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  color: BuyingGroupColors.green,
                  size: 22,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.nextDealHeadline,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: BuyingGroupColors.greenDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        context.l10n.nextDealSubtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Up to date footer
          const Center(
            child: Text(
              'You\'re up to date',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xCC718077),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFigmaGroupCard(
    BuildContext context, {
    required BuyingGroup group,
    required SellerPromotion? promotion,
    required BuyingGroupStatus status,
    required String currentUserId,
    required VoidCallback onTap,
  }) {
    final isMember = group.participantFor(currentUserId) != null;
    final isCreator = group.creatorId == currentUserId;
    final unitPrice = group.unitPrice;
    final originalPrice = group.originalPrice;

    return SurfaceCard(
      onTap: onTap,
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
                    const SizedBox(height: 2),
                    Text(
                      'Created by ${group.creatorName} · ${group.location}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              GroupStatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 12),

          // Product info row
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image(
                  image: promotionImageProvider(promotion?.image ?? ''),
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 44,
                    height: 44,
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
                      promotion != null
                          ? '${promotion.productName} · ${promotion.sellerName}'
                          : group.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCreator
                          ? 'Created by you · ${group.targetQuantity}-unit target'
                          : isMember
                          ? 'You\'re a member · ${group.targetQuantity}-unit target'
                          : 'Open community deal',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.greenDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          GroupDeadlineLabel(deadline: group.deadline),
          const SizedBox(height: 10),

          // Dual progress bars
          DualProgressBar(
            participantsCurrent: group.activeParticipantCount,
            participantsTarget: group.targetParticipants,
            unitsCurrent: group.committedQuantity,
            unitsTarget: group.targetQuantity,
          ),
          const SizedBox(height: 10),

          // Pricing info
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Group price: ${formatPrice(unitPrice, context.l10n.dzdCurrency)}/u',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      'Original price: ${formatPrice(originalPrice, context.l10n.dzdCurrency)}/u',
                      style: const TextStyle(
                        fontSize: 10,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(group.targetQuantity - group.committedQuantity).clamp(0, group.targetQuantity)} units left',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.green,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: BuyingGroupColors.border),

          // Footer link
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'View Group',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.green,
                ),
              ),
              Icon(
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
