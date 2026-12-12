import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_asset_picker.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_manage_promotion_screen.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class SellerCreatePromotionScreen extends StatefulWidget {
  const SellerCreatePromotionScreen({super.key, this.editingPromotion});

  final SellerPromotion? editingPromotion;

  @override
  State<SellerCreatePromotionScreen> createState() =>
      _SellerCreatePromotionScreenState();
}

class _SellerCreatePromotionScreenState
    extends State<SellerCreatePromotionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _stockController;
  late final TextEditingController _locationController;
  late final TextEditingController _initialGroupNameController;

  late String _condition;
  late String _category;
  late String _image;
  late bool _allowBuyerGroups;
  late bool _hasDeadline;
  late DateTime _deadline;
  late bool _deliveryAvailable;
  bool _createInitialGroup = false;
  int _initialGroupUnits = 2;
  late List<PriceTier> _tiers;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingPromotion;
    _nameController = TextEditingController(text: editing?.productName ?? '');
    _descController = TextEditingController(text: editing?.description ?? '');
    _stockController = TextEditingController(
      text: editing == null ? '' : '${editing.totalStock}',
    );
    _locationController = TextEditingController(text: editing?.location ?? '');
    _initialGroupNameController = TextEditingController();

    _condition = editing?.condition ?? 'New';
    _category = editing?.category ?? 'Electronics';
    _image = editing?.image ?? '';
    _allowBuyerGroups = editing?.allowBuyerCreatedGroups ?? true;
    _hasDeadline = editing?.deadline != null;
    _deadline =
        editing?.deadline ?? DateTime.now().add(const Duration(days: 5));
    _deliveryAvailable = editing?.deliveryAvailable ?? true;
    _tiers = List<PriceTier>.from(
      editing?.tiers ??
          const [PriceTier(minQuantity: 1, unitPrice: 0, savings: 0)],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _stockController.dispose();
    _locationController.dispose();
    _initialGroupNameController.dispose();
    super.dispose();
  }

  Future<void> _editTierDialog(int index) async {
    final tier = _tiers[index];
    final minQtyController = TextEditingController(text: '${tier.minQuantity}');
    final priceController = TextEditingController(text: '${tier.unitPrice}');

    final updated = await showDialog<PriceTier>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          index == 0
              ? dialogContext.l10n.tierEditorFirstTitle
              : dialogContext.l10n.tierEditorTitle(index + 1),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0) ...[
              TextField(
                controller: minQtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: dialogContext.l10n.minimumGroupUnits,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: dialogContext.l10n.unitPriceCurrencyLabel,
                border: OutlineInputBorder(),
              ),
            ),
          ],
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
              final qty = index == 0
                  ? 1
                  : (int.tryParse(minQtyController.text.trim()) ??
                        tier.minQuantity);
              final price =
                  int.tryParse(priceController.text.trim()) ?? tier.unitPrice;
              Navigator.of(dialogContext).pop(
                PriceTier(
                  minQuantity: qty.clamp(1, 999),
                  unitPrice: price.clamp(100, 10000000),
                ),
              );
            },
            child: Text(dialogContext.l10n.saveTier),
          ),
        ],
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _tiers[index] = updated;
        final basePrice = _tiers.first.unitPrice;
        for (var i = 0; i < _tiers.length; i++) {
          _tiers[i] = _tiers[i].copyWith(
            savings: (basePrice - _tiers[i].unitPrice).clamp(0, basePrice),
          );
        }
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      minQtyController.dispose();
      priceController.dispose();
    });
  }

  void _addTier() {
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;
    final groupTargets =
        _tiers
            .map((tier) => tier.minQuantity)
            .where((quantity) => quantity > 1)
            .toList()
          ..sort();
    final minTarget = groupTargets.isEmpty ? 2 : groupTargets.first;
    final nextQuantity = _tiers.length < 2
        ? minTarget.clamp(2, stock > 1 ? stock : 2).toInt()
        : _tiers.last.minQuantity + 1;
    setState(() {
      _tiers.add(
        PriceTier(minQuantity: nextQuantity, unitPrice: 0, savings: 0),
      );
    });
  }

  int _minGroupTarget(int stock) {
    final targets =
        _tiers
            .map((tier) => tier.minQuantity)
            .where((quantity) => quantity > 1)
            .toList()
          ..sort();
    return targets.isEmpty ? 2 : targets.first;
  }

  int _maxGroupTarget(int stock) {
    final targets =
        _tiers
            .map((tier) => tier.minQuantity)
            .where((quantity) => quantity > 1)
            .toList()
          ..sort();
    return targets.isEmpty ? (stock > 2 ? stock : 2) : targets.last;
  }

  Future<void> _chooseDeadline() async {
    final now = DateTime.now();
    final initialDate = _deadline.isBefore(now)
        ? now.add(const Duration(days: 1))
        : _deadline;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null || !mounted) return;
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!selected.isAfter(DateTime.now())) {
      _showFormMessage(context.l10n.chooseDeadlineInFuture);
      return;
    }
    setState(() => _deadline = selected);
  }

  void _removeTier(int index) {
    if (index == 0) return;
    setState(() => _tiers.removeAt(index));
  }

  bool _hasValidPricing({required bool requireGroupTier}) {
    if (_tiers.isEmpty || _tiers.first.minQuantity != 1) return false;
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;
    final sorted = List<PriceTier>.from(_tiers)
      ..sort((a, b) => a.minQuantity.compareTo(b.minQuantity));
    if (sorted.any(
      (tier) =>
          tier.minQuantity < 1 ||
          tier.minQuantity > stock ||
          tier.unitPrice < 1,
    )) {
      return false;
    }
    if (sorted.map((tier) => tier.minQuantity).toSet().length !=
        sorted.length) {
      return false;
    }
    if (requireGroupTier && !sorted.any((tier) => tier.minQuantity > 1)) {
      return false;
    }
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].unitPrice >= sorted[i - 1].unitPrice) return false;
    }
    return true;
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasValidPricing(requireGroupTier: false)) {
      _showFormMessage(context.l10n.positiveTierPriceError);
      return;
    }
    final repo = context.read<SellerPromotionRepository>();
    final profile = repo.businessProfile;
    final totalStock = int.parse(_stockController.text.trim());
    final minTarget = _minGroupTarget(totalStock);
    final maxTarget = _maxGroupTarget(totalStock);

    try {
      await repo.publishPromotion(
        sellerId: profile.sellerId,
        sellerName: profile.storeName,
        productName: _nameController.text.trim(),
        description: _descController.text.trim(),
        condition: _condition,
        category: _category,
        totalStock: totalStock,
        image: _image,
        tiers: _tiers,
        minGroupTarget: minTarget,
        maxGroupTarget: maxTarget,
        allowBuyerCreatedGroups: _allowBuyerGroups,
        deliveryAvailable: _deliveryAvailable,
        location: _locationController.text.trim(),
        deadline: _hasDeadline ? _deadline : null,
        asDraft: true,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.promotionDraftSaved),
          backgroundColor: BuyingGroupColors.green,
        ),
      );
      Navigator.of(context).pop();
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

  void _showFormMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: BuyingGroupColors.red),
    );
  }

  void _openReview() {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasValidPricing(requireGroupTier: true)) {
      _showFormMessage(context.l10n.baseAndGroupTierError);
      return;
    }
    final totalStock = int.parse(_stockController.text.trim());
    final minTarget = _minGroupTarget(totalStock);
    final maxTarget = _maxGroupTarget(totalStock);

    final promoRepo = context.read<SellerPromotionRepository>();
    final groupCubit = context.read<BuyingGroupCubit>();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SellerReviewPromotionScreen(
          promotionRepository: promoRepo,
          buyingGroupCubit: groupCubit,
          editingPromotion: widget.editingPromotion,
          productName: _nameController.text.trim(),
          description: _descController.text.trim(),
          condition: _condition,
          category: _category,
          totalStock: totalStock,
          image: _image,
          tiers: List<PriceTier>.from(_tiers),
          minGroupTarget: minTarget,
          maxGroupTarget: maxTarget,
          allowBuyerCreatedGroups: _allowBuyerGroups,
          deliveryAvailable: _deliveryAvailable,
          location: _locationController.text.trim(),
          deadline: _hasDeadline ? _deadline : null,
          createInitialGroup: _createInitialGroup,
          initialGroupName: _initialGroupNameController.text.trim(),
          initialGroupUnits: _initialGroupUnits,
        ),
      ),
    );
  }

  String _conditionLabel(String value) {
    final l10n = context.l10n;
    return switch (value) {
      'New' => l10n.conditionNew,
      'Like New' => l10n.conditionLikeNew,
      'Good' => l10n.conditionGood,
      'Refurbished' => l10n.conditionRefurbished,
      'Used' => l10n.conditionUsed,
      _ => value,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.editingPromotion != null;
    final storeName = context.read<SellerPromotionRepository>().businessProfile.storeName;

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
              isEditing
                  ? l10n.sellerPromotionEditTitle
                  : l10n.sellerPromotionCreateTitle,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: BuyingGroupColors.ink),
            onPressed: _saveDraft,
            tooltip: l10n.saveDraft,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: BuyingGroupColors.greenTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  storeName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.goodDealStartsHere,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.sellerPromotionSetupDescription,
              style: TextStyle(
                fontSize: 12,
                color: BuyingGroupColors.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),

            Text(
              l10n.productDetailsStep,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.productNameLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.enterProductNameError
                        : null,
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    l10n.descriptionLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    l10n.conditionLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _condition,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: ['New', 'Like New', 'Good', 'Refurbished']
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(_conditionLabel(c)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _condition = v);
                    },
                  ),
                  const SizedBox(height: 12),

                  Text(
                    l10n.totalStockLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final parsed = int.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed < 1) {
                        return l10n.positiveStockValidation;
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      suffixText: l10n.unitPlural,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.stockIntegerInstructions,
                    style: TextStyle(
                      fontSize: 11,
                      color: BuyingGroupColors.muted,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    l10n.productPhotoOptional,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  PromotionAssetPicker(
                    selectedAsset: _image,
                    onSelected: (asset) => setState(() => _image = asset),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    l10n.categoryLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items:
                        [
                              'Electronics',
                              'Fashion',
                              'Beauty',
                              'Food',
                              'Home',
                              'Outdoor',
                            ]
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(l10n.localizeCategory(c)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Text(
              l10n.makeItWorthSharing,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.groupTierInstructions,
              style: TextStyle(
                fontSize: 11,
                color: BuyingGroupColors.muted,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),

            for (var i = 0; i < _tiers.length; i++) ...[
              SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                i == 0
                                    ? l10n.tierOneBuyAlone
                                    : l10n.tierNumberGroupUnits(
                                        i + 1,
                                        _tiers[i].minQuantity,
                                      ),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: BuyingGroupColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                i == 0
                                    ? l10n.noGroupRequired
                                    : l10n.tierSavingsPerUnit(
                                        formatPrice(
                                          _tiers[i].savings,
                                          l10n.dzdCurrency,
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
                        if (i > 0)
                          IconButton(
                            onPressed: () => _removeTier(i),
                            tooltip: l10n.removeTierTooltip,
                            icon: const Icon(
                              Icons.delete_outline,
                              color: BuyingGroupColors.red,
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: i == 0
                                ? BuyingGroupColors.canvas
                                : BuyingGroupColors.amberTint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            formatPrice(_tiers[i].unitPrice, l10n.dzdCurrency),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: i == 0
                                  ? BuyingGroupColors.ink
                                  : BuyingGroupColors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => _editTierDialog(i),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        side: const BorderSide(color: BuyingGroupColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        l10n.editTierAction,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: _addTier,
              icon: const Icon(Icons.add),
              label: Text(l10n.addPriceTier),
            ),
            const SizedBox(height: 12),

            Text(
              l10n.groundRulesHeading,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.promotionConditionsHeading,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.promotionConditionsDescription,
                    style: TextStyle(
                      fontSize: 11,
                      color: BuyingGroupColors.muted,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.allowBuyerCreatedGroups,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      l10n.eligibleBuyersChooseTarget,
                      style: TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    value: _allowBuyerGroups,
                    activeThumbColor: BuyingGroupColors.green,
                    onChanged: (v) => setState(() => _allowBuyerGroups = v),
                  ),
                  const Divider(height: 12),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.setPromotionDeadline,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      _hasDeadline
                          ? context.l10n.promotionEndsDate(
                              formatGroupDeadline(
                                _deadline,
                                noDeadlineLabel: context.l10n.noDeadline,
                              ),
                            )
                          : l10n.optionalPromotionEndDate,
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    value: _hasDeadline,
                    activeThumbColor: BuyingGroupColors.green,
                    onChanged: (v) {
                      setState(() => _hasDeadline = v);
                      if (v) _chooseDeadline();
                    },
                  ),
                  if (_hasDeadline) ...[
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: _chooseDeadline,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        '${MaterialLocalizations.of(context).formatMediumDate(_deadline)} · '
                        '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_deadline))}',
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),

                  Text(
                    l10n.sellerLocationLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.optionalDeliveryPerPublication,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      _deliveryAvailable
                          ? l10n.deliveryPickupAvailable
                          : l10n.deliveryNotAvailablePickupOnly,
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    value: _deliveryAvailable,
                    activeThumbColor: BuyingGroupColors.green,
                    onChanged: (v) => setState(() => _deliveryAvailable = v),
                  ),
                  const Divider(height: 12),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.createInitialGroup,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      l10n.publishWithoutSellerGroup,
                      style: TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    value: _createInitialGroup,
                    activeThumbColor: BuyingGroupColors.green,
                    onChanged: (v) => setState(() => _createInitialGroup = v),
                  ),
                  if (_createInitialGroup) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _initialGroupNameController,
                      decoration: InputDecoration(
                        labelText: l10n.initialGroupNameLabel,
                        hintText: l10n.initialGroupNameHint,
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          l10n.initialUnitsLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          onPressed: _initialGroupUnits > 1
                              ? () => setState(() => _initialGroupUnits--)
                              : null,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 20,
                            color: BuyingGroupColors.green,
                          ),
                        ),
                        Text(
                          '$_initialGroupUnits',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _initialGroupUnits++),
                          icon: const Icon(
                            Icons.add_circle_outline,
                            size: 20,
                            color: BuyingGroupColors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BuyingGroupColors.greenTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.promotionOwnedByBusiness(storeName),
                style: const TextStyle(
                  fontSize: 11,
                  color: BuyingGroupColors.greenDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _openReview,
                icon: const Icon(Icons.check, size: 18),
                label: Text(
                  isEditing
                      ? l10n.reviewPromotionChanges
                      : l10n.reviewSellerPromotion,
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
            if (!isEditing) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: _saveDraft,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: BuyingGroupColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.savePromotionAsDraft,
                    style: TextStyle(
                      color: BuyingGroupColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SellerReviewPromotionScreen extends StatefulWidget {
  const SellerReviewPromotionScreen({
    super.key,
    this.editingPromotion,
    required this.productName,
    required this.description,
    required this.condition,
    required this.category,
    required this.totalStock,
    required this.image,
    required this.tiers,
    required this.minGroupTarget,
    required this.maxGroupTarget,
    required this.allowBuyerCreatedGroups,
    required this.deliveryAvailable,
    required this.location,
    this.deadline,
    required this.createInitialGroup,
    required this.initialGroupName,
    required this.initialGroupUnits,
    this.promotionRepository,
    this.buyingGroupCubit,
  });

  final SellerPromotion? editingPromotion;
  final String productName;
  final String description;
  final String condition;
  final String category;
  final int totalStock;
  final String image;
  final List<PriceTier> tiers;
  final int minGroupTarget;
  final int maxGroupTarget;
  final bool allowBuyerCreatedGroups;
  final bool deliveryAvailable;
  final String location;
  final DateTime? deadline;
  final bool createInitialGroup;
  final String initialGroupName;
  final int initialGroupUnits;
  final SellerPromotionRepository? promotionRepository;
  final BuyingGroupCubit? buyingGroupCubit;

  @override
  State<SellerReviewPromotionScreen> createState() =>
      _SellerReviewPromotionScreenState();
}

class _SellerReviewPromotionScreenState
    extends State<SellerReviewPromotionScreen> {
  bool _publishing = false;

  Future<void> _publish() async {
    setState(() => _publishing = true);
    final promoRepo = widget.promotionRepository ?? context.read<SellerPromotionRepository>();
    final groupRepo = widget.buyingGroupCubit ?? context.read<BuyingGroupCubit>();
    final profile = promoRepo.businessProfile;

    try {
      final SellerPromotion result;
      if (widget.editingPromotion != null) {
        final sortedTiers = List<PriceTier>.from(widget.tiers)
          ..sort((a, b) => a.minQuantity.compareTo(b.minQuantity));
        final basePrice = sortedTiers.first.unitPrice;
        final lowestPrice = sortedTiers.last.unitPrice;
        final thresholds = sortedTiers
            .where((t) => t.minQuantity > 1)
            .map((t) => t.minQuantity)
            .toList();
        result = await promoRepo.updatePromotion(
          widget.editingPromotion!.copyWith(
            productName: widget.productName,
            description: widget.description,
            condition: widget.condition,
            category: widget.category,
            totalStock: widget.totalStock,
            availableStock: widget.totalStock,
            image: widget.image,
            tiers: sortedTiers,
            quantityThresholds: thresholds.isEmpty
                ? [widget.minGroupTarget]
                : thresholds,
            basePrice: basePrice,
            lowestPrice: lowestPrice,
            minGroupTarget: widget.minGroupTarget,
            maxGroupTarget: widget.maxGroupTarget,
            allowBuyerCreatedGroups: widget.allowBuyerCreatedGroups,
            deliveryAvailable: widget.deliveryAvailable,
            location: widget.location,
            deadline: widget.deadline,
            clearDeadline: widget.deadline == null,
            isActive: true,
            status: PromotionStatus.active,
          ),
        );
      } else {
        result = await promoRepo.publishPromotion(
          sellerId: profile.sellerId,
          sellerName: profile.storeName,
          productName: widget.productName,
          description: widget.description,
          condition: widget.condition,
          category: widget.category,
          totalStock: widget.totalStock,
          image: widget.image,
          tiers: widget.tiers,
          minGroupTarget: widget.minGroupTarget,
          maxGroupTarget: widget.maxGroupTarget,
          allowBuyerCreatedGroups: widget.allowBuyerCreatedGroups,
          deliveryAvailable: widget.deliveryAvailable,
          location: widget.location,
          deadline: widget.deadline,
        );
        if (widget.createInitialGroup && result.quantityThresholds.isNotEmpty) {
          final target = result.quantityThresholds.first;
          final groupName = widget.initialGroupName.isEmpty
              ? '${widget.productName} Launch Crew'
              : widget.initialGroupName;
          await groupRepo.createGroup(
            promotionId: result.id,
            name: groupName,
            targetQuantity: target,
            initialQuantity: widget.initialGroupUnits.clamp(1, target),
            deadline: widget.deadline,
            location: widget.location,
            deliveryAvailable: widget.deliveryAvailable,
          );
        }
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SellerPromotionPublishedScreen(
            promotion: result,
            createdInitialGroup: widget.createInitialGroup,
          ),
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
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final promoRepoForName = widget.promotionRepository ?? context.read<SellerPromotionRepository>();
    final storeName = promoRepoForName.businessProfile.storeName;
    final basePrice = widget.tiers.isNotEmpty
        ? widget.tiers.first.unitPrice
        : 22500;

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
              l10n.reviewPromotionTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.sellerPromotionStoreLabel(storeName),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.reviewProductOffer,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 16),

          SurfaceCard(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image(
                    image: promotionImageProvider(widget.image),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 56,
                      height: 56,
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
                        widget.productName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                      Text(
                        '$storeName ✓',
                        style: const TextStyle(
                          fontSize: 12,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.basePricePerUnit(
                          formatPrice(basePrice, l10n.dzdCurrency),
                        ),
                        style: const TextStyle(
                          fontSize: 13,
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
          const SizedBox(height: 12),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.conditionCategoryStockSummary(
                    switch (widget.condition) {
                      'New' => l10n.conditionNew,
                      'Like New' => l10n.conditionLikeNew,
                      'Good' => l10n.conditionGood,
                      'Refurbished' => l10n.conditionRefurbished,
                      'Used' => l10n.conditionUsed,
                      _ => widget.condition,
                    },
                    l10n.localizeCategory(widget.category),
                    widget.totalStock,
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.quantityBasedPriceTiers,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                for (final tier in widget.tiers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      tier.minQuantity == 1
                          ? l10n.buyAloneUnitPrice(
                              formatPrice(tier.unitPrice, l10n.dzdCurrency),
                            )
                          : l10n.groupTierUnitPrice(
                              tier.minQuantity,
                              formatPrice(tier.unitPrice, l10n.dzdCurrency),
                              formatPrice(tier.savings, l10n.dzdCurrency),
                            ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ),
                const Divider(height: 20),
                Text(
                  l10n.sellerLocationValue(widget.location),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.deliveryAvailable
                      ? l10n.deliveryOrPickupAvailable
                      : l10n.deliveryUnavailablePickupOnly,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.allowBuyerCreatedGroups
                      ? l10n.buyerCreatedGroupsAllowed
                      : l10n.sellerManagedGroupsOnly,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.initialGroupAndDeadline(
                    widget.createInitialGroup
                        ? l10n.initialSellerGroupIncluded
                        : l10n.noInitialSellerGroup,
                    formatGroupDeadline(
                      widget.deadline,
                      noDeadlineLabel: l10n.noDeadline,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            l10n.sellerPromotionPolicy,
            style: TextStyle(
              fontSize: 11,
              color: BuyingGroupColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _publishing ? null : _publish,
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _publishing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      widget.editingPromotion != null
                          ? l10n.savePromotionChanges
                          : l10n.publishSellerPromotion,
                      style: const TextStyle(fontWeight: FontWeight.w700),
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
                l10n.editPromotionAction,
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

class SellerPromotionPublishedScreen extends StatelessWidget {
  const SellerPromotionPublishedScreen({
    super.key,
    required this.promotion,
    this.createdInitialGroup = false,
  });

  final SellerPromotion promotion;
  final bool createdInitialGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
              l10n.promotionPublishedTitle,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.sellerPromotionLiveLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.yourPromotionIsLive,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.greenDark,
            ),
          ),
          const SizedBox(height: 16),

          SurfaceCard(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image(
                    image: promotionImageProvider(promotion.image),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 56,
                      height: 56,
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
                        promotion.productName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                      Text(
                        '${promotion.sellerName} ✓',
                        style: const TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.promotionUnitsAndLowestPrice(
                          promotion.quantityThresholds.isNotEmpty
                              ? promotion.quantityThresholds.last
                              : promotion.minGroupTarget,
                          formatPrice(promotion.lowestPrice, l10n.dzdCurrency),
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promotion.productName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.publishedPromotionDetails(
                    createdInitialGroup
                        ? l10n.initialGroupCreated
                        : l10n.initialGroupNotCreated,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  promotion.deliveryAvailable
                      ? l10n.deliveryOrPickupAvailable
                      : l10n.deliveryUnavailablePickupOnly,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      SellerManagePromotionScreen(promotionId: promotion.id),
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
                l10n.manageThisPromotion,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.doneReturnWorkspace,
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
