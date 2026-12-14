import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/notifications/presentation/notification_bell.dart';

class SellerWorkspaceDashboardScreen extends StatelessWidget {
  const SellerWorkspaceDashboardScreen({
    super.key,
    required this.onSwitchTab,
    this.onCreatePromotion,
  });

  final ValueChanged<int> onSwitchTab;
  final VoidCallback? onCreatePromotion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final promotionRepository = context.watch<SellerPromotionRepository>();
    final groups = context.watch<BuyingGroupCubit>();
    final profile = promotionRepository.businessProfile;
    final promotions = promotionRepository.promotionsForSeller(
      profile.sellerId,
    );
    final promotionIds = promotions.map((promotion) => promotion.id).toSet();
    final sellerGroups = groups.groups
        .where((group) => promotionIds.contains(group.promotionId))
        .toList(growable: false);
    final activePromotions = promotions.where((promotion) {
      return promotion.isLive &&
          promotion.availableStock > 0 &&
          !promotion.hasStockDataWarning;
    }).length;
    final activeBuyers = sellerGroups.fold<int>(
      0,
      (total, group) => total + group.activeParticipantCount,
    );

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              profile.storeName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerDashboardHeader,
              style: const TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          NotificationBell(userId: profile.sellerId),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          if (promotionRepository.isLoading || groups.isLoading)
            const LinearProgressIndicator(),
          const SizedBox(height: 14),
          SurfaceCard(
            backgroundColor: BuyingGroupColors.greenDark,
            borderColor: BuyingGroupColors.greenDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerBannerTag,
                  style: const TextStyle(
                    color: Color(0xFFD6E9DE),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  l10n.welcomeBackUser(_firstName(profile.ownerName, l10n)),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.sellerDashboardSubtitle,
                  style: const TextStyle(
                    color: Color(0xFFD6E9DE),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  '$activePromotions',
                  l10n.activePromotionsStat,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statCard(
                  '${sellerGroups.length}',
                  l10n.buyingGroupsStat,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statCard('$activeBuyers', l10n.participatingBuyersStat),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onCreatePromotion ?? () => onSwitchTab(1),
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                l10n.createNewPromotion,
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
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.yourPromotionsHeading,
                style: const TextStyle(
                  color: BuyingGroupColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton(
                onPressed: () => onSwitchTab(1),
                child: Text(l10n.viewAll),
              ),
            ],
          ),
          if (promotionRepository.isLoading && promotions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (promotions.isEmpty)
            SurfaceCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.local_offer_outlined,
                    color: BuyingGroupColors.green,
                    size: 30,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noSellerPromotions,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: BuyingGroupColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l10n.noSellerPromotionsSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: BuyingGroupColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final promotion in promotions.take(3))
              _promotionRow(context, promotion),
          const SizedBox(height: 12),
          SurfaceCard(
            onTap: () => onSwitchTab(2),
            child: Row(
              children: [
                const Icon(
                  Icons.groups_2_outlined,
                  color: BuyingGroupColors.green,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.reviewBuyingGroupsPrompt,
                    style: const TextStyle(
                      color: BuyingGroupColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: BuyingGroupColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _firstName(String name, AppLocalizations l10n) {
    final trimmed = name.trim();
    return trimmed.isEmpty
        ? l10n.thereFallback
        : trimmed.split(RegExp(r'\s+')).first;
  }

  Widget _statCard(String value, String label) => Container(
    height: 82,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: BuyingGroupColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: BuyingGroupColors.green,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 2,
          style: const TextStyle(
            color: BuyingGroupColors.muted,
            fontSize: 9,
            height: 1.2,
          ),
        ),
      ],
    ),
  );

  Widget _promotionRow(BuildContext context, SellerPromotion promotion) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: SurfaceCard(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image(
                  image: promotionImageProvider(promotion.image),
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 58,
                    height: 58,
                    color: BuyingGroupColors.greenTint,
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: BuyingGroupColors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promotion.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: BuyingGroupColors.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.availableStatusLabel(
                        promotion.availableStock,
                        promotion.status.name,
                      ),
                      style: const TextStyle(
                        color: BuyingGroupColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: BuyingGroupColors.muted),
            ],
          ),
        ),
      );
}
