import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_group_detail_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_groups_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_create_promotion_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_orders_screens.dart';
import 'package:codeal/l10n/l10n.dart';

class SellerManagePromotionScreen extends StatefulWidget {
  const SellerManagePromotionScreen({super.key, required this.promotionId});

  final String promotionId;

  @override
  State<SellerManagePromotionScreen> createState() =>
      _SellerManagePromotionScreenState();
}

class _SellerManagePromotionScreenState
    extends State<SellerManagePromotionScreen> {
  late TextEditingController _stockController;
  bool _initializedStock = false;

  @override
  void initState() {
    super.initState();
    _stockController = TextEditingController();
  }

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  SellerPromotion? _findPromotion(SellerPromotionRepository repo) {
    for (final p in repo.allPromotions) {
      if (p.id == widget.promotionId) return p;
    }
    return null;
  }

  Future<void> _saveStock(SellerPromotion promo, int committedUnits) async {
    final parsed = int.tryParse(_stockController.text.trim());
    if (parsed == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.validStockNumber)));
      return;
    }
    try {
      await context.read<SellerPromotionRepository>().updateStock(
        promotionId: promo.id,
        newTotalStock: parsed,
        committedUnits: committedUnits,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.inventoryStockSaved),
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
  }

  Future<void> _editTier(SellerPromotion promo, int index) async {
    final tier = promo.tiers[index];
    final controller = TextEditingController(text: '${tier.unitPrice}');
    final newPrice = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          tier.minQuantity == 1
              ? dialogContext.l10n.editBuyAlonePrice
              : dialogContext.l10n.editQuantityTierPrice(tier.minQuantity),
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
              final val = int.tryParse(controller.text.trim());
              Navigator.of(dialogContext).pop(val);
            },
            child: Text(dialogContext.l10n.updateTier),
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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.priceTierUpdatedForFutureGroups),
        backgroundColor: BuyingGroupColors.green,
      ),
    );
  }

  Future<void> _showSettingsSheet(SellerPromotion promo) async {
    bool delivery = promo.deliveryAvailable;
    bool allowBuyerGroups = promo.allowBuyerCreatedGroups;
    PromotionStatus status = promo.status;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.promotionSettings,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  context.l10n.freeDeliveryAvailable,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: delivery,
                activeThumbColor: BuyingGroupColors.green,
                onChanged: (v) => setModalState(() => delivery = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  context.l10n.allowBuyerCreatedGroups,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: allowBuyerGroups,
                activeThumbColor: BuyingGroupColors.green,
                onChanged: (v) => setModalState(() => allowBuyerGroups = v),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<PromotionStatus>(
                initialValue: status,
                decoration: InputDecoration(
                  labelText: context.l10n.promotionStatusLabel,
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: PromotionStatus.active,
                    child: Text(context.l10n.active),
                  ),
                  DropdownMenuItem(
                    value: PromotionStatus.draft,
                    child: Text(context.l10n.draftStatus),
                  ),
                  DropdownMenuItem(
                    value: PromotionStatus.ended,
                    child: Text(context.l10n.endedStatus),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => status = v);
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BuyingGroupColors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await this.context
                        .read<SellerPromotionRepository>()
                        .updatePromotion(
                          promo.copyWith(
                            deliveryAvailable: delivery,
                            allowBuyerCreatedGroups: allowBuyerGroups,
                            status: status,
                            isActive: status == PromotionStatus.active,
                          ),
                        );
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  },
                  child: Text(
                    context.l10n.saveSettings,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createGroupForPromotion(SellerPromotion promo) async {
    final nameController = TextEditingController(
      text: '${promo.productName} Store Crew',
    );
    final target = promo.quantityThresholds.isNotEmpty
        ? promo.quantityThresholds.first
        : 8;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.createGroupForPromotionTitle),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: dialogContext.l10n.groupNameLabel,
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.createGroup),
          ),
        ],
      ),
    );
    final name = nameController.text.trim();
    nameController.dispose();
    if (confirmed != true || !mounted) return;

    try {
      await context.read<BuyingGroupCubit>().createGroup(
        promotionId: promo.id,
        name: name.isEmpty ? '${promo.productName} Group' : name,
        targetQuantity: target,
        initialQuantity: 1,
        deadline: promo.deadline,
        location: promo.location,
        deliveryAvailable: promo.deliveryAvailable,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.createdGroupForPromotion),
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
  }

  @override
  Widget build(BuildContext context) {
    final promoRepo = context.watch<SellerPromotionRepository>();
    final groupRepo = context.watch<BuyingGroupCubit>();
    final promo = _findPromotion(promoRepo);

    if (promo == null) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(title: Text(context.l10n.managePromotionTitle)),
        body: Center(child: Text(context.l10n.promotionNotFound)),
      );
    }

    if (!_initializedStock) {
      _stockController.text = '${promo.totalStock}';
      _initializedStock = true;
    }

    final associatedGroups = groupRepo.groups
        .where((g) => g.promotionId == promo.id)
        .toList(growable: false);
    final participatingBuyers = associatedGroups.fold<int>(
      0,
      (sum, g) => sum + g.activeParticipantCount,
    );
    final committedUnits = associatedGroups
        .where(
          (g) =>
              g.statusAt(groupRepo.currentTime) !=
                  BuyingGroupStatus.cancelled &&
              g.statusAt(groupRepo.currentTime) != BuyingGroupStatus.expired,
        )
        .fold<int>(0, (sum, g) => sum + g.committedQuantity);
    final availableUnits = (promo.totalStock - committedUnits).clamp(
      0,
      promo.totalStock,
    );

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
              context.l10n.managePromotionTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              context.l10n.sellerPromotionTag(promo.sellerName.toUpperCase()),
              style: const TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: BuyingGroupColors.ink),
            onPressed: () => _showSettingsSheet(promo),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: BuyingGroupColors.greenTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: BuyingGroupColors.greenDark,
                ),
                SizedBox(width: 8),
                Text(
                  context.l10n.managingBusinessPromotion,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image(
              image: promotionImageProvider(promo.image),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 180,
                color: BuyingGroupColors.greenTint,
                child: const Icon(
                  Icons.shopping_bag,
                  size: 48,
                  color: BuyingGroupColors.green,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: promo.status == PromotionStatus.active
                      ? BuyingGroupColors.greenTint
                      : BuyingGroupColors.amberTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  promo.status == PromotionStatus.active
                      ? context.l10n.active
                      : promo.status == PromotionStatus.draft
                      ? context.l10n.draftStatus
                      : context.l10n.endedStatus,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: promo.status == PromotionStatus.active
                        ? BuyingGroupColors.green
                        : BuyingGroupColors.amber,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${context.l10n.localizeCategory(promo.category)} · ${formatGroupDeadline(promo.deadline, noDeadlineLabel: context.l10n.noDeadline)} · ${context.l10n.multiUnitPurchasing}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            promo.productName,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${promo.sellerName} ✓',
            style: const TextStyle(
              fontSize: 12,
              color: BuyingGroupColors.muted,
            ),
          ),
          const SizedBox(height: 14),

          for (var i = 0; i < promo.tiers.length; i++) ...[
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                              fontSize: 12,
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
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                          Text(
                            context.l10n.unitPriceLabel,
                            style: TextStyle(
                              fontSize: 10,
                              color: BuyingGroupColors.muted,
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
                                ? context.l10n.noSavings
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
                          Text(
                            formatPrice(
                              promo.tiers[i].unitPrice,
                              context.l10n.dzdCurrency,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => _editTier(promo, i),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        context.l10n.editTierAction,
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
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 6),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SellerCreatePromotionScreen(
                          editingPromotion: promo,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(
                      context.l10n.editPromotionAction,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BuyingGroupColors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _showSettingsSheet(promo),
                    icon: const Icon(Icons.settings_outlined, size: 16),
                    label: Text(
                      context.l10n.manageSettingsAction,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${associatedGroups.length}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                      Text(
                        context.l10n.associatedGroupsTitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$participatingBuyers',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                      Text(
                        context.l10n.sellerParticipatingBuyers,
                        style: TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Inventory & stock
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.inventoryStockTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      switch (promo.condition) {
                        'New' => context.l10n.conditionNew,
                        'Like New' => context.l10n.conditionLikeNew,
                        'Good' => context.l10n.conditionGood,
                        'Refurbished' => context.l10n.conditionRefurbished,
                        'Used' => context.l10n.conditionUsed,
                        _ => promo.condition,
                      },
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.conditionTitle,
                            style: TextStyle(
                              fontSize: 10,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: BuyingGroupColors.canvas,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: BuyingGroupColors.border,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  switch (promo.condition) {
                                    'New' => context.l10n.conditionNew,
                                    'Like New' => context.l10n.conditionLikeNew,
                                    'Good' => context.l10n.conditionGood,
                                    'Refurbished' =>
                                      context.l10n.conditionRefurbished,
                                    'Used' => context.l10n.conditionUsed,
                                    _ => promo.condition,
                                  },
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  context.l10n.fixedStatus,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: BuyingGroupColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.totalStockLabel,
                            style: TextStyle(
                              fontSize: 10,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              isDense: true,
                              suffixText: context.l10n.unitPlural,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: BuyingGroupColors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BuyingGroupColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.committedUnitsCount(committedUnits),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.l10n.reservedStatus,
                        style: TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: BuyingGroupColors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BuyingGroupColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.availableUnitsCount(availableUnits),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.l10n.liveStatus,
                        style: TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.stockCannotBeReducedBelowCommitted(
                    committedUnits,
                  ),
                  style: const TextStyle(
                    fontSize: 10,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => _saveStock(promo, committedUnits),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BuyingGroupColors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      context.l10n.saveStock,
                      style: TextStyle(fontWeight: FontWeight.w700),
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
                  context.l10n.locationAndFulfilment,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: BuyingGroupColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      promo.location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.local_shipping_outlined,
                      size: 16,
                      color: BuyingGroupColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      promo.deliveryAvailable
                          ? context.l10n.deliveryOrPickupAvailable
                          : context.l10n.pickupOnly,
                      style: const TextStyle(
                        fontSize: 12,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ],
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
                  context.l10n.sellerDescription,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  promo.description,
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
                  context.l10n.conditionsAndGroupSettings,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.groupQuantityBounds(
                    promo.minGroupTarget,
                    promo.maxGroupTarget,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                Text(
                  promo.deliveryAvailable
                      ? context.l10n.freeDeliveryIncluded
                      : context.l10n.pickupOnly,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                Text(
                  context.l10n.bothTargetsRequiredBullet,
                  style: TextStyle(fontSize: 12, color: BuyingGroupColors.ink),
                ),
                Text(
                  promo.allowBuyerCreatedGroups
                      ? context.l10n.buyersCanCreateUnitGroups
                      : context.l10n.sellerCreatesGroups,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.associatedGroupsTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => SellerGroupsScreen(
                      sellerId: promo.sellerId,
                      initialPromotionId: promo.id,
                    ),
                  ),
                ),
                child: Text(
                  associatedGroups.length > 3
                      ? context.l10n.seeAllCount(associatedGroups.length)
                      : context.l10n.viewAll,
                  style: TextStyle(
                    color: BuyingGroupColors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (associatedGroups.isEmpty)
            SurfaceCard(
              child: Text(
                context.l10n.noGroupsStartedForPromotion,
                style: TextStyle(color: BuyingGroupColors.muted, fontSize: 12),
              ),
            )
          else
            for (final group in associatedGroups.take(3)) ...[
              SurfaceCard(
                onTap: () {
                  final phase = group.currentPhase(groupRepo.currentTime);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          phase == GroupLifecyclePhase.awaitingSeller ||
                              phase == GroupLifecyclePhase.targetReached
                          ? SellerApproveGroupScreen(groupId: group.id)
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            group.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                        ),
                        GroupStatusBadge(
                          status: group.statusAt(groupRepo.currentTime),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.createdByUser(group.creatorName),
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DualProgressBar(
                      participantsCurrent: group.activeParticipantCount,
                      participantsTarget: group.targetParticipants,
                      unitsCurrent: group.committedQuantity,
                      unitsTarget: group.targetQuantity,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.manageGroupAction,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: BuyingGroupColors.green,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          size: 15,
                          color: BuyingGroupColors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => _createGroupForPromotion(promo),
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                context.l10n.createGroupForPromotionTitle,
                style: TextStyle(fontWeight: FontWeight.w700),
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
        ],
      ),
    );
  }
}
