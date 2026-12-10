import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_create_promotion_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_manage_promotion_screen.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class SellerPromotionsScreen extends StatefulWidget {
  const SellerPromotionsScreen({super.key});

  @override
  State<SellerPromotionsScreen> createState() => _SellerPromotionsScreenState();
}

class _SellerPromotionsScreenState extends State<SellerPromotionsScreen> {
  String _filter = 'All';

  Future<void> _editTierDialog(SellerPromotion promo, int index) async {
    final tier = promo.tiers[index];
    final controller = TextEditingController(text: '${tier.unitPrice}');
    final newPrice = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          tier.minQuantity == 1
              ? dialogContext.l10n.groupTierBuyAlone
              : dialogContext.l10n.groupTierQuantityUnits(tier.minQuantity),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: dialogContext.l10n.unitPriceCurrencyLabel,
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dialogContext)
                  .pop(int.tryParse(controller.text.trim()));
            },
            child: Text(dialogContext.l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newPrice == null || !mounted) return;

    final updatedTiers = List<PriceTier>.from(promo.tiers);
    updatedTiers[index] = tier.copyWith(unitPrice: newPrice);
    final basePrice = updatedTiers.first.unitPrice;
    final normalized = updatedTiers
        .map(
          (t) => t.copyWith(
            savings: (basePrice - t.unitPrice).clamp(0, basePrice),
          ),
        )
        .toList();
    await context.read<SellerPromotionRepository>().updatePromotion(
      promo.copyWith(
        tiers: normalized,
        basePrice: basePrice,
        lowestPrice: normalized.last.unitPrice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final promoRepo = context.watch<SellerPromotionRepository>();
    final groupRepo = context.watch<BuyingGroupCubit>();
    final profile = promoRepo.businessProfile;
    final allSellerPromos = promoRepo.promotionsForSeller(profile.sellerId);

    final activeCount = allSellerPromos
        .where(
          (p) =>
              p.status == PromotionStatus.active &&
              p.isActive &&
              p.availableStock > 0 &&
              !p.hasStockDataWarning,
        )
        .length;
    final draftsCount = allSellerPromos
        .where((p) => p.status == PromotionStatus.draft)
        .length;
    final endedCount = allSellerPromos
        .where(
          (p) =>
              p.status == PromotionStatus.ended ||
              (!p.isActive && p.status != PromotionStatus.draft),
        )
        .length;

    final filtered = allSellerPromos.where((p) {
      switch (_filter) {
        case 'Active':
          return p.status == PromotionStatus.active &&
              p.isActive &&
              p.availableStock > 0 &&
              !p.hasStockDataWarning;
        case 'Drafts':
          return p.status == PromotionStatus.draft;
        case 'Ended':
          return p.status == PromotionStatus.ended ||
              (!p.isActive && p.status != PromotionStatus.draft);
        case 'All':
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.navPromotions,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              context.l10n.sellerWorkspaceHeader,
              style: const TextStyle(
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
          if (promoRepo.isLoading) const LinearProgressIndicator(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.yourStorefrontLive,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: BuyingGroupColors.greenTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.l10n.activeCountBadge(activeCount),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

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
              label: Text(
                context.l10n.createNewPromotion,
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
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  [
                    ('All', allSellerPromos.length),
                    ('Active', activeCount),
                    ('Drafts', draftsCount),
                    ('Ended', endedCount),
                  ].map((item) {
                    final selected = _filter == item.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          '${switch (item.$1) {
                            'All' => context.l10n.allPromotionsFilter,
                            'Active' => context.l10n.active,
                            'Drafts' => context.l10n.draftStatus,
                            _ => context.l10n.endedStatus,
                          }} · ${item.$2}',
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
          const SizedBox(height: 14),

          if (filtered.isEmpty && promoRepo.isLoading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            SurfaceCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    context.l10n.noPromotionsForStatus(switch (_filter) {
                      'All' => context.l10n.allPromotionsFilter,
                      'Active' => context.l10n.active,
                      'Drafts' => context.l10n.draftStatus,
                      _ => context.l10n.endedStatus,
                    }),
                    style: const TextStyle(
                      color: BuyingGroupColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final promo in filtered) ...[
              _buildPromotionCard(context, promo, groupRepo),
              const SizedBox(height: 14),
            ],

          Center(
            child: Text(
              context.l10n.promotionsOwnedByStore(profile.storeName),
              style: const TextStyle(
                fontSize: 11,
                color: BuyingGroupColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionCard(
    BuildContext context,
    SellerPromotion promo,
    BuyingGroupCubit groupRepo,
  ) {
    final assocGroups = groupRepo.groups
        .where((g) => g.promotionId == promo.id)
        .toList();

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image(
                  image: promotionImageProvider(promo.image),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 140,
                    color: BuyingGroupColors.greenTint,
                    child: const Icon(
                      Icons.shopping_bag,
                      size: 42,
                      color: BuyingGroupColors.green,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    promo.status == PromotionStatus.active
                        ? context.l10n.active
                        : promo.status == PromotionStatus.draft
                        ? context.l10n.draftStatus
                        : context.l10n.endedStatus,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: promo.status == PromotionStatus.active
                          ? BuyingGroupColors.green
                          : BuyingGroupColors.amber,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            promo.productName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 10),

          for (var i = 0; i < promo.tiers.length; i++) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: BuyingGroupColors.canvas,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BuyingGroupColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            promo.tiers[i].minQuantity == 1
                                ? context.l10n.groupTierBuyAlone
                                : context.l10n.groupTierQuantityUnits(
                                    promo.tiers[i].minQuantity,
                                  ),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                          Text(
                            formatPrice(
                              promo.tiers[i].unitPrice,
                              context.l10n.dzdCurrency,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            promo.tiers[i].minQuantity == 1
                                ? context.l10n.oneUnitLabel
                                : context.l10n.totalGroupQuantityLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          Text(
                            promo.tiers[i].savings == 0
                                ? 'No savings'
                                : context.l10n.saveTierAmount(
                                    formatPrice(
                                      promo.tiers[i].savings,
                                      context.l10n.dzdCurrency,
                                    ),
                                  ),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: promo.tiers[i].savings == 0
                                  ? BuyingGroupColors.muted
                                  : BuyingGroupColors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => _editTierDialog(promo, i),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        context.l10n.manageTierAction,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.associatedGroupsCount(assocGroups.length),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: BuyingGroupColors.ink,
                ),
              ),
              Text(
                context.l10n.availableStockCount(promo.availableStock),
                style: const TextStyle(
                  fontSize: 11,
                  color: BuyingGroupColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SellerManagePromotionScreen(promotionId: promo.id),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BuyingGroupColors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      context.l10n.manage,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SellerCreatePromotionScreen(
                          editingPromotion: promo,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 14),
                    label: Text(
                      context.l10n.editPromotionAction,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BuyingGroupColors.ink,
                      side: const BorderSide(color: BuyingGroupColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
