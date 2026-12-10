import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class CreateBuyingGroupScreen extends StatefulWidget {
  const CreateBuyingGroupScreen({super.key, this.initialPromotionId});

  final String? initialPromotionId;

  @override
  State<CreateBuyingGroupScreen> createState() =>
      _CreateBuyingGroupScreenState();
}

class _CreateBuyingGroupScreenState extends State<CreateBuyingGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _promotionId;
  int? _targetQuantity;
  int _initialQuantity = 1;
  int _participantGoal = 8;
  String _selectedWilaya = 'Alger';
  String _selectedCity = 'Alger Centre';
  bool _hasDeadline = false;
  DateTime _deadline = DateTime.now().add(const Duration(days: 2));
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _promotionId = widget.initialPromotionId;
  }

  SellerPromotion? _selectedPromotion(List<SellerPromotion> promotions) {
    if (promotions.isEmpty) return null;
    final selectedId = _promotionId;
    if (selectedId == null) return promotions.first;
    for (final promotion in promotions) {
      if (promotion.id == selectedId) return promotion;
    }
    return promotions.first;
  }

  int? _selectedTarget(SellerPromotion? promotion) {
    if (promotion == null || promotion.quantityThresholds.isEmpty) return null;
    final target = _targetQuantity;
    if (target != null && promotion.quantityThresholds.contains(target)) {
      return target;
    }
    return promotion.quantityThresholds.first;
  }

  List<SellerPromotion> _availablePromotions(
    List<SellerPromotion> promotions,
  ) => promotions
      .where(
        (promotion) =>
            promotion.isLive &&
            promotion.allowBuyerCreatedGroups &&
            promotion.availableStock > 0 &&
            promotion.quantityThresholds.any(
              (quantity) => quantity <= promotion.availableStock,
            ),
      )
      .toList(growable: false);

  Future<void> _submit(SellerPromotion promotion, int targetQuantity) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final groups = context.read<BuyingGroupCubit>();
    final groupName = '${promotion.productName} group';
    final location = [
      _selectedCity.trim(),
      _selectedWilaya.trim(),
    ].where((part) => part.isNotEmpty).join(', ');

    try {
      await groups.createGroup(
        promotionId: promotion.id,
        name: groupName,
        targetQuantity: targetQuantity,
        initialQuantity: _initialQuantity,
        deadline: _hasDeadline ? _deadline : null,
        targetParticipants: _participantGoal,
        location: location.isEmpty ? null : location,
        deliveryAvailable: promotion.deliveryAvailable,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.groupCreatedSuccess(groupName)),
          backgroundColor: BuyingGroupColors.green,
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final promotionRepository = context.watch<SellerPromotionRepository>();
    final promotions = _availablePromotions(
      promotionRepository.activePromotions,
    );
    final selectedPromo = _selectedPromotion(promotions);
    final selectedTarget = _selectedTarget(selectedPromo);

    if (promotionRepository.isLoading) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(title: Text(context.l10n.createYourGroup)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (promotions.isEmpty) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(title: Text(context.l10n.createYourGroup)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.noActivePromotionsForGroups,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (selectedPromo == null) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(title: Text(context.l10n.createYourGroup)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.promotionUnavailableForGroupCreation,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (selectedPromo.quantityThresholds.isEmpty) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(title: Text(context.l10n.createYourGroup)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.promotionHasNoGroupTiers,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final promo = selectedPromo;
    final target = selectedTarget ?? promo.quantityThresholds.first;
    final currentTier = promo.getUnlockedTier(target);
    final unitPrice = currentTier?.unitPrice ?? promo.lowestPrice;
    final subtotal = _initialQuantity * unitPrice;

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
              context.l10n.createYourGroup,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              context.l10n.createGroupTagline,
              style: TextStyle(color: BuyingGroupColors.muted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: BuyingGroupColors.ink),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.choosePromotion,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: promotions
                        .map((promotion) {
                          final selected = promotion.id == promo.id;
                          return ChoiceChip(
                            key: Key('promotion-choice-${promotion.id}'),
                            avatar: Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.local_offer_outlined,
                              size: 16,
                              color: selected
                                  ? Colors.white
                                  : BuyingGroupColors.green,
                            ),
                            label: Text(
                              '${promotion.productName} · ${promotion.sellerName}',
                            ),
                            selected: selected,
                            selectedColor: BuyingGroupColors.green,
                            labelStyle: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : BuyingGroupColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) {
                              setState(() {
                                _promotionId = promotion.id;
                                _targetQuantity = null;
                                _initialQuantity = 1;
                                _hasDeadline = false;
                              });
                            },
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.activePromotionsWithTiersOnly,
                    style: TextStyle(
                      fontSize: 11,
                      color: BuyingGroupColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Mini Product card
            SurfaceCard(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image(
                      image: promotionImageProvider(promo.image),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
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
                          promo.productName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: BuyingGroupColors.ink,
                          ),
                        ),
                        Text(
                          '${promo.sellerName} ✓',
                          style: const TextStyle(
                            fontSize: 11,
                            color: BuyingGroupColors.muted,
                          ),
                        ),
                        Text(
                          formatPrice(unitPrice, context.l10n.dzdCurrency),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: BuyingGroupColors.greenDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            SurfaceCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    color: BuyingGroupColors.green,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.groupNameLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: BuyingGroupColors.muted,
                          ),
                        ),
                        Text(
                          '${promo.productName} group',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: BuyingGroupColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Selected group price tiers
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.selectedGroupPrice,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final tier in promo.tiers)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.l10n.groupTierPrice(
                              tier.minQuantity,
                              formatPrice(
                                tier.unitPrice,
                                context.l10n.dzdCurrency,
                              ),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                          if (tier.savings > 0)
                            Text(
                              context.l10n.saveAmountPerUnit(
                                formatPrice(
                                  tier.savings,
                                  context.l10n.dzdCurrency,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: BuyingGroupColors.green,
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.targetUnitsLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: BuyingGroupColors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: promo.quantityThresholds.map((qty) {
                      final isSelected = target == qty;
                      return ChoiceChip(
                        label: Text(
                          context.l10n.quantityUnits(qty),
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: isSelected,
                        selectedColor: BuyingGroupColors.green,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : BuyingGroupColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _targetQuantity = qty;
                            if (_initialQuantity > qty) _initialQuantity = qty;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Participant goal & Location
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.participantCapacitySeparate,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('participant-goal-field'),
                    initialValue: '$_participantGoal',
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final goal = int.tryParse(value ?? '');
                      return goal != null && goal >= 2
                          ? null
                          : context.l10n.minimumParticipantsValidation;
                    },
                    onChanged: (value) =>
                        _participantGoal = int.tryParse(value) ?? 0,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    context.l10n.yourWilayaForGroup,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('wilaya-field'),
                    initialValue: _selectedWilaya,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => _selectedWilaya = val,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    context.l10n.yourCityForGroup,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    key: const Key('city-field'),
                    initialValue: _selectedCity,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => _selectedCity = val,
                  ),
                  const SizedBox(height: 14),

                  Text(
                    context.l10n.yourPersonalQuantity,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _initialQuantity > 1
                            ? () => setState(() => _initialQuantity--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        color: BuyingGroupColors.green,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: BuyingGroupColors.canvas,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: BuyingGroupColors.border),
                        ),
                        child: Text(
                          context.l10n.quantityUnits(_initialQuantity),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: BuyingGroupColors.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _initialQuantity < target
                            ? () => setState(() => _initialQuantity++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                        color: BuyingGroupColors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.groupInitialCommitmentSummary(
                      _initialQuantity,
                      target,
                      target - _initialQuantity,
                      formatPrice(subtotal, context.l10n.dzdCurrency),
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
            const SizedBox(height: 12),

            GroupDeadlineControl(
              enabled: _hasDeadline,
              deadline: _deadline,
              onEnabledChanged: (enabled) =>
                  setState(() => _hasDeadline = enabled),
              onDeadlineChanged: (deadline) =>
                  setState(() => _deadline = deadline),
            ),
            const SizedBox(height: 12),

            // Delivery notice badge
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: promo.deliveryAvailable
                    ? BuyingGroupColors.greenTint
                    : BuyingGroupColors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    color: promo.deliveryAvailable
                        ? BuyingGroupColors.green
                        : BuyingGroupColors.muted,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.groupDeliverySubtotalSummary(
                        promo.deliveryAvailable
                            ? context.l10n.deliveryAvailable
                            : context.l10n.pickupOnly,
                        _initialQuantity,
                        formatPrice(subtotal, context.l10n.dzdCurrency),
                        target,
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: promo.deliveryAvailable
                            ? BuyingGroupColors.greenDark
                            : BuyingGroupColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : () => _submit(promo, target),
                icon: const Icon(Icons.group_add_outlined, size: 18),
                label: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        context.l10n.createGroup,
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
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  context.l10n.cancel,
                  style: TextStyle(color: BuyingGroupColors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
