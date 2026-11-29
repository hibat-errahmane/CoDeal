import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/buying_group.dart';
import '../../repositories/buying_group_repository.dart';
import '../../repositories/seller_promotion_repository.dart';
import '../../widgets/buying_group_components.dart';

class PublishBuyerRequestScreen extends StatefulWidget {
  const PublishBuyerRequestScreen({super.key});

  @override
  State<PublishBuyerRequestScreen> createState() =>
      _PublishBuyerRequestScreenState();
}

class _PublishBuyerRequestScreenState extends State<PublishBuyerRequestScreen> {
  int _step =
      1; // 1 = product details, 2 = group setup, 3 = review, 4 = published

  final _productNameController = TextEditingController(
    text: 'Soundcore Q45 Headphones',
  );
  final _descriptionController = TextEditingController(
    text: 'Looking for Soundcore Q45 headphones: new, over-ear, black, adaptive noise cancellation and wireless listening. Let\'s coordinate a shared purchase.',
  );
  String _condition = 'New';
  String _category = 'Electronics';

  int _participantGoal = 8;
  int _myQuantity = 2;
  int _targetQuantity = 10;
  String _wilaya = 'Alger';
  String _city = 'Alger Centre';
  bool _deliveryAvailable = false;
  bool _deadlineEnabled = true;
  DateTime _deadline = DateTime.now().add(const Duration(days: 5));

  bool _submitting = false;
  BuyingGroup? _createdGroup;

  @override
  void dispose() {
    _productNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _publishRequest() async {
    setState(() => _submitting = true);
    final repo = context.read<BuyingGroupRepository>();
    final promoRepo = context.read<SellerPromotionRepository>();
    final firstPromo = promoRepo.activePromotions.isNotEmpty
        ? promoRepo.activePromotions.first
        : null;

    try {
      final group = await repo.createGroup(
        promotionId: firstPromo?.id ?? 'promo_soundcore_q45',
        name: '${_productNameController.text} request',
        targetQuantity: _targetQuantity,
        initialQuantity: _myQuantity,
        deadline: _deadlineEnabled ? _deadline : null,
      );
      if (!mounted) return;
      setState(() {
        _createdGroup = group;
        _step = 4;
      });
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
    if (_step == 4) return _buildPublished();

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () {
            if (_step > 1) {
              setState(() => _step--);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _step == 1
                  ? 'Publish a request'
                  : _step == 2
                  ? 'Group setup'
                  : 'Review request',
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              'BUYER WORKSPACE',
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
      body: _step == 1
          ? _buildStep1()
          : _step == 2
          ? _buildStep2()
          : _buildStep3(),
    );
  }

  Widget _buildStep1() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '1 of 3 · Product details',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: BuyingGroupColors.green,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Bring buyers together.',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: BuyingGroupColors.greenDark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Publish a buyer request, not a seller promotion. Coordinate demand; the seller defines quantity-based prices.',
          style: TextStyle(
            fontSize: 13,
            color: BuyingGroupColors.muted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),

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
              TextField(
                controller: _productNameController,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),

              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),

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
                value: _condition,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: ['New', 'Like New', 'Good']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _condition = val);
                },
              ),
              const SizedBox(height: 14),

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
                value: _category,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: ['Electronics', 'Fashion', 'Beauty', 'Home']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _category = val);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => setState(() => _step = 2),
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Continue to group setup',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '2 of 3 · Participants and quantity',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: BuyingGroupColors.green,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Set an exact group size.',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: BuyingGroupColors.greenDark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Exact participant capacity AND target units must both be reached. Count people and units separately.',
          style: TextStyle(
            fontSize: 13,
            color: BuyingGroupColors.muted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),

        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Participant goal · separate from units',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(text: '$_participantGoal'),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed > 0) _participantGoal = parsed;
                },
              ),
              const SizedBox(height: 14),

              const Text(
                'Your committed quantity · units',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(text: '$_myQuantity'),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed > 0) _myQuantity = parsed;
                },
              ),
              const SizedBox(height: 14),

              const Text(
                'Target total group quantity · units',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _targetQuantity,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: [5, 8, 10, 12]
                    .map(
                      (u) =>
                          DropdownMenuItem(value: u, child: Text('$u units')),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _targetQuantity = val);
                },
              ),
              const SizedBox(height: 14),

              const Text(
                'Wilaya for this publication',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(text: _wilaya),
                onChanged: (val) => _wilaya = val,
              ),
              const SizedBox(height: 14),

              const Text(
                'City / commune for this publication',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(text: _city),
                onChanged: (val) => _city = val,
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Offer delivery for this publication',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                  Switch(
                    value: _deliveryAvailable,
                    activeThumbColor: BuyingGroupColors.green,
                    onChanged: (val) =>
                        setState(() => _deliveryAvailable = val),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GroupDeadlineControl(
          enabled: _deadlineEnabled,
          deadline: _deadline,
          onEnabledChanged: (enabled) =>
              setState(() => _deadlineEnabled = enabled),
          onDeadlineChanged: (deadline) => setState(() => _deadline = deadline),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => setState(() => _step = 3),
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Review request',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '3 of 3 · Check before publishing',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: BuyingGroupColors.green,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ready to coordinate?',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: BuyingGroupColors.greenDark,
          ),
        ),
        const SizedBox(height: 16),

        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _productNameController.text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_condition · $_category',
                style: const TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Goal: $_participantGoal participants · 1 person committed',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.greenDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your commitment: $_myQuantity units · Target: $_targetQuantity units',
                style: const TextStyle(
                  fontSize: 13,
                  color: BuyingGroupColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Location: $_city, $_wilaya',
                style: const TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _deliveryAvailable ? 'Delivery available' : 'Pickup only',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BuyingGroupColors.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Deadline: ${formatGroupDeadline(_deadlineEnabled ? _deadline : null)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: BuyingGroupColors.muted,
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
            onPressed: _submitting ? null : _publishRequest,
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
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Publish buyer request',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildPublished() {
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Request published',
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'BUYER WORKSPACE · LIVE',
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
            'Your group is published.',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.greenDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _productNameController.text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 16),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1 people · goal $_participantGoal · $_myQuantity/$_targetQuantity units committed',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your request is now available to other buyers. Invite participants and coordinate quantities.',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Deadline: ${formatGroupDeadline(_createdGroup?.deadline)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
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
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'View my published request',
                style: TextStyle(fontWeight: FontWeight.w700),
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
                'Go to My Groups',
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
