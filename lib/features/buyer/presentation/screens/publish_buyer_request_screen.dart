
import 'package:flutter/material.dart';

import 'package:codeal/features/buyer/data/repositories/firestore_buyer_request_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';

class PublishBuyerRequestScreen extends StatefulWidget {
  const PublishBuyerRequestScreen({super.key});

  @override
  State<PublishBuyerRequestScreen> createState() =>
      _PublishBuyerRequestScreenState();
}

class _PublishBuyerRequestScreenState
    extends State<PublishBuyerRequestScreen> {
  // ==========================================
  // PUBLICATION STEPS
  // ==========================================

  int _step = 1;

  // ==========================================
  // FIRESTORE REPOSITORY
  // ==========================================

  final FirestoreBuyerRequestRepository _requestRepository =
      FirestoreBuyerRequestRepository();

  String? _createdRequestId;

  // ==========================================
  // FORM CONTROLLERS
  // ==========================================

  final _productNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _participantGoalController =
      TextEditingController(text: '8');

  final _myQuantityController =
      TextEditingController(text: '2');

  final _wilayaController = TextEditingController();
  final _cityController = TextEditingController();

  // ==========================================
  // PRODUCT INFORMATION
  // ==========================================

  String _condition = 'New';
  String _category = 'Electronics';

  // ==========================================
  // GROUP INFORMATION
  // ==========================================

  int _participantGoal = 8;
  int _myQuantity = 2;
  int _targetQuantity = 10;

  String _wilaya = '';
  String _city = '';

  bool _deliveryAvailable = false;

  bool _deadlineEnabled = true;

  DateTime _deadline =
      DateTime.now().add(const Duration(days: 5));

  bool _submitting = false;

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    _productNameController.dispose();
    _descriptionController.dispose();
    _participantGoalController.dispose();
    _myQuantityController.dispose();
    _wilayaController.dispose();
    _cityController.dispose();

    super.dispose();
  }

  // ==========================================
  // HELPER: SHOW MESSAGE
  // ==========================================

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            error ? BuyingGroupColors.red : BuyingGroupColors.green,
      ),
    );
  }

  // ==========================================
  // STEP 1 VALIDATION
  // ==========================================

  bool _validateProductDetails() {
    if (_productNameController.text.trim().isEmpty) {
      _showMessage('Please enter a product name.', error: true);
      return false;
    }

    return true;
  }

  // ==========================================
  // STEP 2 VALIDATION
  // ==========================================

  bool _validateGroupDetails() {
    final participants =
        int.tryParse(_participantGoalController.text);

    final quantity =
        int.tryParse(_myQuantityController.text);

    if (participants == null || participants < 2) {
      _showMessage(
        'At least two participants are required.',
        error: true,
      );
      return false;
    }

    if (quantity == null || quantity < 1) {
      _showMessage(
        'Enter a valid initial quantity.',
        error: true,
      );
      return false;
    }

    if (quantity > _targetQuantity) {
      _showMessage(
        'Your quantity cannot exceed the group target.',
        error: true,
      );
      return false;
    }

    if (_deadlineEnabled && !_deadline.isAfter(DateTime.now())) {
      _showMessage(
        'Please select a future deadline.',
        error: true,
      );
      return false;
    }

    _participantGoal = participants;
    _myQuantity = quantity;
    _wilaya = _wilayaController.text.trim();
    _city = _cityController.text.trim();

    return true;
  }

  // ==========================================
  // PUBLISH BUYER REQUEST TO FIRESTORE
  // ==========================================

  Future<void> _publishRequest() async {
    if (_submitting) return;

    if (!_validateProductDetails()) return;
    if (!_validateGroupDetails()) return;

    setState(() => _submitting = true);

    try {
      final requestId =
          await _requestRepository.publishRequest(
        productName: _productNameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        condition: _condition,
        participantGoal: _participantGoal,
        initialQuantity: _myQuantity,
        targetQuantity: _targetQuantity,
        wilaya: _wilaya,
        city: _city,
        deliveryAvailable: _deliveryAvailable,
        deadline: _deadlineEnabled ? _deadline : null,
      );

      if (!mounted) return;

      setState(() {
        _createdRequestId = requestId;
        _step = 4;
      });

      _showMessage('Buyer request published successfully!');
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (_step == 4) {
      return _buildPublished();
    }

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: BuyingGroupColors.ink,
          ),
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

  // ==========================================
  // STEP 1: PRODUCT DETAILS
  // ==========================================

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
          'Publish a buyer request, not a seller promotion. '
          'Coordinate demand; the seller defines quantity-based prices.',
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
                  hintText: 'Enter product name',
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
                  hintText: 'Describe what you are looking for...',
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
                initialValue: _condition,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),

                items: ['New', 'Like New', 'Good']
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ),
                    )
                    .toList(),

                onChanged: (val) {
                  if (val != null) {
                    setState(() => _condition = val);
                  }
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
                initialValue: _category,
                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),

                items: [
                  'Electronics',
                  'Fashion',
                  'Beauty',
                  'Home',
                ]
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ),
                    )
                    .toList(),

                onChanged: (val) {
                  if (val != null) {
                    setState(() => _category = val);
                  }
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
            onPressed: () {
              if (!_validateProductDetails()) return;

              setState(() => _step = 2);
            },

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

  // ==========================================
  // STEP 2: GROUP SETUP
  // ==========================================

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
          'Exact participant capacity AND target units must both '
          'be reached. Count people and units separately.',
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
                controller: _participantGoalController,
                keyboardType: TextInputType.number,

                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),

                onChanged: (val) {
                  _participantGoal =
                      int.tryParse(val) ?? 0;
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
                controller: _myQuantityController,
                keyboardType: TextInputType.number,

                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),

                onChanged: (val) {
                  _myQuantity = int.tryParse(val) ?? 0;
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
                initialValue: _targetQuantity,

                decoration: const InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                ),

                items: [5, 8, 10, 12]
                    .map(
                      (u) => DropdownMenuItem(
                        value: u,
                        child: Text('$u units'),
                      ),
                    )
                    .toList(),

                onChanged: (val) {
                  if (val != null) {
                    setState(() => _targetQuantity = val);
                  }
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
                controller: _wilayaController,
                decoration: const InputDecoration(
                  hintText: 'Enter wilaya',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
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
                controller: _cityController,
                decoration: const InputDecoration(
                  hintText: 'Enter city or commune',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  const Expanded(
                    child: Text(
                      'Offer delivery for this publication',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                  ),

                  Switch(
                    value: _deliveryAvailable,
                    activeThumbColor: BuyingGroupColors.green,

                    onChanged: (val) {
                      setState(() => _deliveryAvailable = val);
                    },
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

          onEnabledChanged: (enabled) {
            setState(() => _deadlineEnabled = enabled);
          },

          onDeadlineChanged: (deadline) {
            setState(() => _deadline = deadline);
          },
        ),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 48,

          child: ElevatedButton(
            onPressed: () {
              if (!_validateGroupDetails()) return;

              setState(() => _step = 3);
            },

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

  // ==========================================
  // STEP 3: REVIEW REQUEST
  // ==========================================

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

              if (_descriptionController.text.trim().isNotEmpty) ...[
                const SizedBox(height: 10),

                Text(
                  _descriptionController.text.trim(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: BuyingGroupColors.ink,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              Text(
                'Goal: $_participantGoal participants · '
                '1 person committed',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.greenDark,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Your commitment: $_myQuantity units · '
                'Target: $_targetQuantity units',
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
                _deliveryAvailable
                    ? 'Delivery available'
                    : 'Pickup only',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: BuyingGroupColors.green,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Deadline: ${formatGroupDeadline(
                  _deadlineEnabled ? _deadline : null,
                )}',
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

  // ==========================================
  // STEP 4: PUBLICATION SUCCESS
  // ==========================================

  Widget _buildPublished() {
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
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
          const Icon(
            Icons.check_circle_rounded,
            size: 70,
            color: BuyingGroupColors.green,
          ),

          const SizedBox(height: 16),

          const Text(
            'Your request is published!',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.greenDark,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _productNameController.text,
            textAlign: TextAlign.center,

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
                  '1 participant · goal $_participantGoal · '
                  '$_myQuantity/$_targetQuantity units committed',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Your request has been saved in CoDeal. '
                  'Other buyers can discover it and coordinate '
                  'their quantities.',
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Deadline: ${formatGroupDeadline(
                    _deadlineEnabled ? _deadline : null,
                  )}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),

                const SizedBox(height: 10),

                const Divider(),

                const SizedBox(height: 6),

                const Text(
                  'Publication reference',
                  style: TextStyle(
                    fontSize: 11,
                    color: BuyingGroupColors.muted,
                  ),
                ),

                const SizedBox(height: 4),

                SelectableText(
                  _createdRequestId ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
              onPressed: () => Navigator.of(context).pop(),

              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              child: const Text(
                'Back to buyer workspace',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
