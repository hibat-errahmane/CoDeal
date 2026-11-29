import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/buying_group.dart';
import '../../models/seller_promotion.dart';
import '../../repositories/buying_group_repository.dart';
import '../../repositories/seller_promotion_repository.dart';
import '../../widgets/buying_group_components.dart';
import 'seller_manage_promotion_screen.dart';
import 'seller_workspace_shell.dart';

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
  late final TextEditingController _minTargetController;
  late final TextEditingController _maxTargetController;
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

  static const _images = [
    ('assets/images/headphones.png', 'q45-headphones.jpg'),
    ('assets/images/coffee.png', 'espresso-coffee.png'),
    ('assets/images/tote.png', 'canvas-tote.png'),
    ('assets/images/serum.png', 'glow-serum.png'),
    ('assets/images/bag.png', 'desk-item.png'),
    ('assets/images/bottle.png', 'trail-bottle.png'),
  ];

  @override
  void initState() {
    super.initState();
    final editing = widget.editingPromotion;
    _nameController = TextEditingController(
      text: editing?.productName ?? 'Soundcore Q45 Headphones',
    );
    _descController = TextEditingController(
      text: editing?.description ?? 'Tune into rich, detailed sound with adaptive noise cancellation, all-day comfort and up to 50 hours of wireless listening. Get more from every moment, together.',
    );
    _stockController = TextEditingController(
      text: '${editing?.totalStock ?? 34}',
    );
    _minTargetController = TextEditingController(
      text: '${editing?.minGroupTarget ?? 5}',
    );
    _maxTargetController = TextEditingController(
      text: '${editing?.maxGroupTarget ?? 12}',
    );
    _locationController = TextEditingController(
      text: editing?.location ?? 'Alger Centre, Alger',
    );
    _initialGroupNameController = TextEditingController();

    _condition = editing?.condition ?? 'New';
    _category = editing?.category ?? 'Electronics';
    _image = editing?.image ?? 'assets/images/headphones.png';
    _allowBuyerGroups = editing?.allowBuyerCreatedGroups ?? true;
    _hasDeadline = editing?.deadline != null;
    _deadline =
        editing?.deadline ?? DateTime.now().add(const Duration(days: 5));
    _deliveryAvailable = editing?.deliveryAvailable ?? true;
    _tiers = List<PriceTier>.from(
      editing?.tiers ??
          const [
            PriceTier(minQuantity: 1, unitPrice: 22500, savings: 0),
            PriceTier(minQuantity: 5, unitPrice: 19500, savings: 3000),
            PriceTier(minQuantity: 8, unitPrice: 17250, savings: 5250),
            PriceTier(minQuantity: 10, unitPrice: 15000, savings: 7500),
          ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _stockController.dispose();
    _minTargetController.dispose();
    _maxTargetController.dispose();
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
          index == 0 ? 'Edit Tier 1 · Buy alone' : 'Edit Tier ${index + 1}',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0) ...[
              TextField(
                controller: minQtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minimum group units',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Unit price (DZD)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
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
            child: const Text('Save tier'),
          ),
        ],
      ),
    );

    minQtyController.dispose();
    priceController.dispose();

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
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = context.read<SellerPromotionRepository>();
    final profile = repo.businessProfile;
    final totalStock = int.tryParse(_stockController.text.trim()) ?? 10;
    final minTarget = int.tryParse(_minTargetController.text.trim()) ?? 5;
    final maxTarget = int.tryParse(_maxTargetController.text.trim()) ?? 12;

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
        const SnackBar(
          content: Text('Promotion saved as draft.'),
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

  void _openReview() {
    if (!_formKey.currentState!.validate()) return;
    final totalStock = int.tryParse(_stockController.text.trim()) ?? 34;
    final minTarget = int.tryParse(_minTargetController.text.trim()) ?? 5;
    final maxTarget = int.tryParse(_maxTargetController.text.trim()) ?? 12;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SellerReviewPromotionScreen(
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

  @override
  Widget build(BuildContext context) {
    final storeName = context
        .watch<SellerPromotionRepository>()
        .businessProfile
        .storeName;
    final isEditing = widget.editingPromotion != null;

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
              isEditing ? 'Edit Promotion' : 'Create Promotion',
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              'SELLER WORKSPACE',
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
            tooltip: 'Save draft',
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
            const Text(
              'A good deal starts here.',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add your product and configure quantity-based group prices, stock, condition and delivery options.',
              style: TextStyle(
                fontSize: 12,
                color: BuyingGroupColors.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Product details',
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
                  const Text(
                    'Product name',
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
                        ? 'Enter a product name'
                        : null,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Description',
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
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Product condition',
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
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _condition = v);
                    },
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Total stock',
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
                      if (parsed == null || parsed < 1)
                        return 'Enter at least 1 unit';
                      return null;
                    },
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      suffixText: 'units',
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Enter a non-negative integer. Group targets must fit available stock.',
                    style: TextStyle(
                      fontSize: 11,
                      color: BuyingGroupColors.muted,
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Product photos',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      _image,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 150,
                        color: BuyingGroupColors.greenTint,
                        child: const Icon(
                          Icons.image_outlined,
                          size: 40,
                          color: BuyingGroupColors.green,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final img in _images)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => setState(() => _image = img.$1),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _image == img.$1
                                        ? BuyingGroupColors.green
                                        : BuyingGroupColors.border,
                                    width: _image == img.$1 ? 2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    img.$1,
                                    width: 44,
                                    height: 44,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox(width: 44, height: 44),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Category',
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
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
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

            const Text(
              'Make it worth sharing',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Group-buy pricing tiers · Buyers choose their personal quantity separately. Configure the total group quantity required for each tier.',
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
                                    ? 'Tier 1 · Buy alone'
                                    : 'Tier ${i + 1} · ${_tiers[i].minQuantity}+ total group units',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: BuyingGroupColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                i == 0
                                    ? 'No group required'
                                    : 'Save ${_tiers[i].savings} DZD per unit',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: BuyingGroupColors.muted,
                                ),
                              ),
                            ],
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
                            '${_tiers[i].unitPrice} DZD',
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
                      child: const Text(
                        'Edit tier',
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
            const SizedBox(height: 12),

            const Text(
              'Set the ground rules',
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
                  const Text(
                    'Promotion conditions',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Set exact participant capacity and target units. Both must be reached. Price edits apply only to future groups; committed prices are protected.',
                    style: TextStyle(
                      fontSize: 11,
                      color: BuyingGroupColors.muted,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Group target range (units)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _minTargetController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Minimum',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _maxTargetController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Maximum',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Allow buyer-created groups',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: const Text(
                      'Eligible buyers can choose a target within your limits.',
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
                    title: const Text(
                      'Set a promotion deadline',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      _hasDeadline
                          ? 'Ends ${formatGroupDeadline(_deadline)}'
                          : 'Optional · off means no promotion end date',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    value: _hasDeadline,
                    activeThumbColor: BuyingGroupColors.green,
                    onChanged: (v) => setState(() => _hasDeadline = v),
                  ),
                  const SizedBox(height: 8),

                  const Text(
                    'Seller location',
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
                    title: const Text(
                      'Delivery · optional per publication',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      _deliveryAvailable
                          ? 'Available · Free delivery / pickup'
                          : 'Not available · Pickup only',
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
                    title: const Text(
                      'Create an initial group',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    subtitle: const Text(
                      'Optional · off: Publish without a seller-owned group.',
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
                      decoration: const InputDecoration(
                        labelText: 'Initial group name',
                        hintText: 'e.g. Store Launch Crew',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text(
                          'Initial units: ',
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
                'This promotion belongs to $storeName. Only your business can edit or manage it.',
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
                      ? 'Review promotion changes'
                      : 'Review seller promotion',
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
                  child: const Text(
                    'Save as draft',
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

  @override
  State<SellerReviewPromotionScreen> createState() =>
      _SellerReviewPromotionScreenState();
}

class _SellerReviewPromotionScreenState
    extends State<SellerReviewPromotionScreen> {
  bool _publishing = false;

  Future<void> _publish() async {
    setState(() => _publishing = true);
    final promoRepo = context.read<SellerPromotionRepository>();
    final groupRepo = context.read<BuyingGroupRepository>();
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
    final storeName = context
        .watch<SellerPromotionRepository>()
        .businessProfile
        .storeName;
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
          children: const [
            Text(
              'Review promotion',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'SELLER WORKSPACE',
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
            'SELLER PROMOTION · ${storeName.toUpperCase()}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Review your product offer',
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
                  child: Image.asset(
                    widget.image,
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
                        'Base price: $basePrice DZD / unit',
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
                  '${widget.condition} · ${widget.category} · ${widget.totalStock} units in stock',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Quantity-based price tiers',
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
                          ? '1 unit: ${tier.unitPrice} DZD each'
                          : '${tier.minQuantity}+ units: ${tier.unitPrice} DZD each (save ${tier.savings} DZD)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ),
                const Divider(height: 20),
                Text(
                  'Seller location: ${widget.location}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.deliveryAvailable
                      ? 'Delivery available · Free delivery / pickup'
                      : 'Delivery not available · Pickup only',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.allowBuyerCreatedGroups
                      ? 'Buyer-created groups allowed'
                      : 'Seller-managed groups only',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.createInitialGroup ? "Initial seller group included" : "No initial seller group"} · ${formatGroupDeadline(widget.deadline)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'You are publishing a seller product promotion, not a buyer request. Buyers coordinate participants and quantities; you define stock, delivery and price tiers.',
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
                          ? 'Save promotion changes'
                          : 'Publish seller promotion',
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
              child: const Text(
                'Edit promotion',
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
              'Promotion published',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'SELLER WORKSPACE',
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
          const Text(
            'SELLER PROMOTION · LIVE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your promotion is live.',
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
                  child: Image.asset(
                    promotion.image,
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
                        '${promotion.quantityThresholds.isNotEmpty ? promotion.quantityThresholds.last : promotion.minGroupTarget}+ total units · ${promotion.lowestPrice} DZD / unit',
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
                  'Your stock, seller quantity tiers and delivery choice are visible in buyer discovery. ${createdInitialGroup ? "An initial group has been created." : "No initial group has been created."}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  promotion.deliveryAvailable
                      ? 'Delivery available · Free delivery / pickup'
                      : 'Delivery not available · Pickup only',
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
              child: const Text(
                'Manage this promotion',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerWorkspaceShell(initialTab: 1),
                ),
                (route) => false,
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'View My Promotions',
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerWorkspaceShell(initialTab: 0),
                ),
                (route) => false,
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Back to Dashboard',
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
