import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/l10n/l10n.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  int _step = 1; // 1 = select location & quantity, 2 = review
  int _quantity = 1;
  String _selectedWilaya = 'Alger';
  String _selectedCity = 'Alger Centre';
  bool _submitting = false;

  final List<String> _wilayas = const [
    'Alger',
    'Oran',
    'Constantine',
    'Blida',
    'Béjaïa',
    'Tizi Ouzou',
    'Sétif',
    'Annaba',
  ];

  final Map<String, List<String>> _citiesByWilaya = const {
    'Alger': [
      'Alger Centre',
      'Bab Ezzouar',
      'Kouba',
      'Chéraga',
      'Bir Mourad Raïs',
      'El Biar',
    ],
    'Oran': ['Oran Centre', 'Es Sénia', 'Bir El Djir'],
    'Constantine': ['Constantine Centre', 'El Khroub', 'Ali Mendjeli'],
    'Blida': ['Blida Centre', 'Boufarik', 'Ouled Yaïch'],
  };

  @override
  void initState() {
    super.initState();
    final repo = context.read<BuyingGroupCubit>();
    final maxJoin = repo.maxJoinQuantity(widget.group.id);
    _quantity = maxJoin > 0 ? 1 : 0;
  }

  Future<void> _confirmJoin() async {
    final repo = context.read<BuyingGroupCubit>();
    final maxQuantity = repo.maxJoinQuantity(widget.group.id);
    if (_quantity < 1 || _quantity > maxQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.groupNoUnitsAvailable),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await repo.joinGroup(
        groupId: widget.group.id,
        quantity: _quantity,
        deliveryWilaya: _selectedWilaya,
        deliveryCity: _selectedCity,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.joinedGroupSuccess(widget.group.name, _quantity),
          ),
          backgroundColor: BuyingGroupColors.green,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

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
          onPressed: () {
            if (_step == 2) {
              setState(() => _step = 1);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _step == 1 ? l10n.joinThisGroup : l10n.reviewCommitment,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.buyerWorkspace,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: _step == 1 ? _buildStep1() : _buildStep2(),
    );
  }

  Widget _buildStep1() {
    final l10n = context.l10n;
    final repo = context.watch<BuyingGroupCubit>();
    final maxUnits = repo.maxJoinQuantity(widget.group.id);
    final currentGroup = repo.findById(widget.group.id) ?? widget.group;
    final unitPrice = currentGroup.unitPrice;
    final subtotal = _quantity * unitPrice;
    final afterUnits = currentGroup.committedQuantity + _quantity;
    final afterParts =
        currentGroup.activeParticipantCount +
        (currentGroup.participantFor(repo.currentActor.id) == null ? 1 : 0);

    final cities = _citiesByWilaya[_selectedWilaya] ?? ['Centre'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          currentGroup.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: BuyingGroupColors.ink,
          ),
        ),
        const SizedBox(height: 12),

        // Product summary card
        SurfaceCard(
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image(
                  image: promotionImageProvider(widget.promotion?.image ?? ''),
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 44,
                    height: 44,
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
                      widget.promotion?.productName ?? currentGroup.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      '${widget.promotion?.sellerName ?? l10n.defaultSellerName} ✓',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    Text(
                      l10n.targetQuantityPrice(
                        currentGroup.targetQuantity,
                        unitPrice.toString(),
                      ),
                      style: const TextStyle(
                        fontSize: 11,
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

        Text(
          l10n.groupParticipationSummary(
            currentGroup.activeParticipantCount,
            currentGroup.targetParticipants,
            currentGroup.committedQuantity,
            currentGroup.targetQuantity,
          ),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: BuyingGroupColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          currentGroup.deliveryAvailable
              ? l10n.deliveryAndPickupAvailable
              : l10n.deliveryUnavailablePickupOnly,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: BuyingGroupColors.greenDark,
          ),
        ),
        const SizedBox(height: 16),

        // Location form
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.chooseGroupLocation,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.receiveOrderLocationHelp,
                style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
              ),
              const SizedBox(height: 14),

              Text(
                l10n.groupWilayaLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedWilaya,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: BuyingGroupColors.border,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _wilayas
                    .map(
                      (w) => DropdownMenuItem(
                        value: w,
                        child: Text(w, style: const TextStyle(fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedWilaya = val;
                      final c = _citiesByWilaya[val];
                      _selectedCity = c != null && c.isNotEmpty
                          ? c.first
                          : 'Centre';
                    });
                  }
                },
              ),
              const SizedBox(height: 12),

              Text(
                l10n.groupCityLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: cities.contains(_selectedCity)
                    ? _selectedCity
                    : cities.first,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: BuyingGroupColors.border,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: cities
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c, style: const TextStyle(fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCity = val);
                },
              ),
              const SizedBox(height: 14),

              Text(
                l10n.yourQuantityUnits,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: BuyingGroupColors.green,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: BuyingGroupColors.canvas,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: BuyingGroupColors.border),
                    ),
                    child: Text(
                      l10n.unitCount(_quantity),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _quantity < maxUnits
                        ? () => setState(() => _quantity++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: BuyingGroupColors.green,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.joinCommitmentSummary(
                  _quantity,
                  unitPrice.toString(),
                  subtotal.toString(),
                  afterParts,
                  currentGroup.targetParticipants,
                  afterUnits,
                  currentGroup.targetQuantity,
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        SurfaceCard(
          child: DualProgressBar(
            participantsCurrent: currentGroup.activeParticipantCount,
            participantsTarget: currentGroup.targetParticipants,
            unitsCurrent: currentGroup.committedQuantity,
            unitsTarget: currentGroup.targetQuantity,
          ),
        ),
        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _submitting || maxUnits < 1 || _quantity > maxUnits
                ? null
                : () => setState(() => _step = 2),
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              maxUnits < 1
                  ? l10n.noUnitsAvailableToJoin
                  : l10n.reviewCommitmentAction,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: BuyingGroupColors.muted),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    final l10n = context.l10n;
    final repo = context.watch<BuyingGroupCubit>();
    final currentGroup = repo.findById(widget.group.id) ?? widget.group;
    final unitPrice = currentGroup.unitPrice;
    final subtotal = _quantity * unitPrice;
    final afterUnits = currentGroup.committedQuantity + _quantity;
    final afterParts =
        currentGroup.activeParticipantCount +
        (currentGroup.participantFor(repo.currentActor.id) == null ? 1 : 0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.reviewYourCommitment,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: BuyingGroupColors.ink,
          ),
        ),
        const SizedBox(height: 14),

        SurfaceCard(
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image(
                  image: promotionImageProvider(widget.promotion?.image ?? ''),
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 44,
                    height: 44,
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
                      widget.promotion?.productName ?? currentGroup.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    Text(
                      '${widget.promotion?.sellerName ?? l10n.defaultSellerName} ✓',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                    Text(
                      l10n.targetQuantityPrice(
                        currentGroup.targetQuantity,
                        unitPrice.toString(),
                      ),
                      style: const TextStyle(
                        fontSize: 11,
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
                l10n.groupCapacitySummary(
                  currentGroup.name,
                  currentGroup.targetParticipants,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.greenDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.yourLocationSummary(_selectedCity, _selectedWilaya),
                style: const TextStyle(
                  fontSize: 13,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.yourCommitmentSummary(_quantity),
                style: const TextStyle(
                  fontSize: 13,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.targetUnitPriceSummary(unitPrice.toString()),
                style: const TextStyle(
                  fontSize: 13,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.targetSubtotalSummary(subtotal.toString()),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.greenDark,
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
                currentGroup.deliveryAvailable
                    ? l10n.deliveryAndPickupAvailable
                    : l10n.deliveryUnavailablePickupOnly,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                currentGroup.deliveryAvailable
                    ? l10n.deliveryToCityOrPickup(
                        _selectedCity,
                        widget.promotion?.sellerName ?? l10n.theSeller,
                      )
                    : l10n.noDeliveryCoordinatePickup(currentGroup.location),
                style: const TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
                  height: 1.35,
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
                l10n.afterJoiningSummary(
                  afterParts,
                  currentGroup.targetParticipants,
                  afterUnits,
                  currentGroup.targetQuantity,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.greenDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.joinPolicyNote,
                style: TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        SurfaceCard(
          child: DualProgressBar(
            participantsCurrent: currentGroup.activeParticipantCount,
            participantsTarget: currentGroup.targetParticipants,
            unitsCurrent: currentGroup.committedQuantity,
            unitsTarget: currentGroup.targetQuantity,
          ),
        ),
        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _submitting ? null : _confirmJoin,
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    l10n.confirmAndJoinGroup,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () => setState(() => _step = 1),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: BuyingGroupColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n.editLocationOrQuantity,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: BuyingGroupColors.muted),
            ),
          ),
        ),
      ],
    );
  }
}
