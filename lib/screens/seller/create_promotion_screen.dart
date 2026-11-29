import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/seller_promotion/seller_promotion_cubit.dart';
import '../../models/user_model.dart';
import '../../models/promotion_model.dart';
import '../../models/price_tier_model.dart';
import '../../theme/app_colors.dart';

class CreatePromotionScreen extends StatefulWidget {
  final UserModel user;

  const CreatePromotionScreen({super.key, required this.user});

  @override
  State<CreatePromotionScreen> createState() => _CreatePromotionScreenState();
}

class _CreatePromotionScreenState extends State<CreatePromotionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _basePrice = TextEditingController();
  final _stock = TextEditingController();
  final _city = TextEditingController();
  final _wilaya = TextEditingController();
  final _delivery = TextEditingController();

  final _picker = ImagePicker();

  final List<_TierInput> _tiers = [];

  XFile? _selectedImage;

  String _category = 'Electronics';
  String _condition = 'New';

  DateTime? _deadline;

  bool _isUploading = false;
  bool _isPublishing = false;

  final List<String> _categories = [
    'Electronics',
    'Fashion',
    'Home & Living',
    'Beauty',
    'Sports',
    'Food & Grocery',
    'Other',
  ];

  final List<String> _conditions = ['New', 'Like new', 'Good', 'Used'];

  @override
  void initState() {
    super.initState();

    _city.text = widget.user.commune ?? '';
    _wilaya.text = widget.user.wilaya ?? '';

    _addTier();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _basePrice.dispose();
    _stock.dispose();
    _city.dispose();
    _wilaya.dispose();
    _delivery.dispose();

    for (final tier in _tiers) {
      tier.dispose();
    }

    super.dispose();
  }

  // ==========================================
  // IMAGE PICKER
  // ==========================================

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null || !mounted) return;

      setState(() {
        _selectedImage = image;
      });
    } catch (error) {
      _showMessage('Unable to select image: $error');
    }
  }

  Future<String> _uploadImage() async {
    final image = _selectedImage;

    if (image == null) {
      throw Exception('Please select a product image.');
    }

    setState(() => _isUploading = true);

    final bytes = await image.readAsBytes();

    final extension = image.name.contains('.')
        ? image.name.split('.').last.toLowerCase()
        : 'jpg';

    final reference = FirebaseStorage.instance
        .ref()
        .child('seller_promotions')
        .child(widget.user.uid)
        .child('${DateTime.now().millisecondsSinceEpoch}.$extension');

    final metadata = SettableMetadata(
      contentType: image.mimeType ?? 'image/jpeg',
    );

    final snapshot = await reference.putData(bytes, metadata);

    final url = await snapshot.ref.getDownloadURL();

    if (mounted) {
      setState(() {
        _isUploading = false;
      });
    }

    return url;
  }

  // ==========================================
  // PRICE TIERS
  // ==========================================

  void _addTier() {
    setState(() {
      _tiers.add(_TierInput());
    });
  }

  void _removeTier(int index) {
    setState(() {
      _tiers.removeAt(index).dispose();
    });
  }

  List<PriceTierModel> _buildTiers() {
    final result = <PriceTierModel>[];

    for (final tier in _tiers) {
      final quantity = int.tryParse(tier.quantity.text.trim());
      final price = double.tryParse(tier.price.text.trim());

      if (quantity != null && price != null) {
        result.add(PriceTierModel(minQuantity: quantity, pricePerUnit: price));
      }
    }

    return result;
  }

  // ==========================================
  // DEADLINE
  // ==========================================

  Future<void> _selectDeadline() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _deadline = DateTime(
          selected.year,
          selected.month,
          selected.day,
          23,
          59,
          59,
        );
      });
    }
  }

  // ==========================================
  // PUBLISH PROMOTION
  // ==========================================

  Future<void> _publishPromotion() async {
    if (_isPublishing) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedImage == null) {
      _showMessage('Please select a product image.');
      return;
    }

    if (_tiers.isEmpty) {
      _showMessage('Add at least one group price tier.');
      return;
    }

    final basePrice = double.parse(_basePrice.text.trim());
    final stock = int.parse(_stock.text.trim());

    final tiers = _buildTiers();

    if (tiers.length != _tiers.length) {
      _showMessage('Check all group pricing fields.');
      return;
    }

    final quantities = tiers.map((tier) => tier.minQuantity).toSet();

    if (quantities.length != tiers.length) {
      _showMessage('Group quantities must be unique.');
      return;
    }

    if (tiers.any(
      (tier) =>
          tier.minQuantity <= 1 ||
          tier.minQuantity > stock ||
          tier.pricePerUnit <= 0 ||
          tier.pricePerUnit >= basePrice,
    )) {
      _showMessage('Check your group quantities and prices.');
      return;
    }

    if (tiers.length != tiers.length) return;

    setState(() => _isPublishing = true);

    try {
      final imageUrl = await _uploadImage();

      if (!mounted) return;

      final promotion = PromotionModel(
        id: '',
        sellerId: widget.user.uid,
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        condition: _condition,
        image: imageUrl,
        seller: widget.user.storeName ?? widget.user.fullName,
        city: _city.text.trim(),
        wilaya: _wilaya.text.trim(),
        delivery: _delivery.text.trim(),
        basePrice: basePrice,
        tiers: tiers,
        stock: stock,
        reservedUnits: 0,
        deadline: _deadline,
        isActive: true,
        isFeatured: false,
        createdAt: DateTime.now(),
      );

      final id = await context.read<SellerPromotionCubit>().createPromotion(
        promotion,
      );

      if (!mounted) return;

      if (id != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Promotion published successfully!'),
            backgroundColor: AppColors.primary,
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPublishing = false;
          _isUploading = false;
        });
      }
    }
  }

  // ==========================================
  // HELPERS
  // ==========================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            validator: _required,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint ?? label,
              hintStyle: const TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 13,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            items: options.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(option, style: const TextStyle(fontSize: 12)),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Promotion',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'SELLER WORKSPACE',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 20),
          children: [
            const Text(
              'Ready to grow your business?',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'A good deal starts here.',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add your product details and create an attractive group offer.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),

            _sectionTitle(
              'Product details',
              'Provide information about your product.',
            ),

            _field(
              'Product name',
              _title,
              hint: 'e.g. Soundcore Q45 Headphones',
            ),

            _field(
              'Description',
              _description,
              hint: 'Describe your product and its features...',
              maxLines: 4,
            ),

            _dropdown('Product condition', _condition, _conditions, (value) {
              if (value != null) {
                setState(() => _condition = value);
              }
            }),

            _field(
              'Base price (DA)',
              _basePrice,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              hint: 'e.g. 14999',
            ),

            _field(
              'Total stock',
              _stock,
              keyboardType: TextInputType.number,
              hint: 'e.g. 34 units',
            ),

            _sectionTitle(
              'Product photo',
              'Add a clear and attractive product image.',
            ),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 190,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F1EB),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.border),
                ),
                child: _selectedImage == null
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 42,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 9),
                            Text(
                              'Choose product photo',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: FutureBuilder(
                          future: _selectedImage!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            return Image.memory(
                              snapshot.data!,
                              fit: BoxFit.contain,
                              width: double.infinity,
                            );
                          },
                        ),
                      ),
              ),
            ),

            TextButton.icon(
              onPressed: _isPublishing ? null : _pickImage,
              icon: const Icon(Icons.edit_outlined, size: 17),
              label: Text(
                _selectedImage == null ? 'Choose photo' : 'Replace photo',
              ),
            ),

            _dropdown('Category', _category, _categories, (value) {
              if (value != null) {
                setState(() => _category = value);
              }
            }),

            _sectionTitle(
              'Make it worth sharing',
              'Create group-buy prices to encourage customers.',
            ),

            ...List.generate(_tiers.length, (index) {
              final tier = _tiers[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tier ${index + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (_tiers.length > 1)
                          IconButton(
                            onPressed: _isPublishing
                                ? null
                                : () => _removeTier(index),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                      ],
                    ),
                    _field(
                      'Minimum group quantity',
                      tier.quantity,
                      keyboardType: TextInputType.number,
                      hint: 'e.g. 5',
                    ),
                    _field(
                      'Price per unit (DA)',
                      tier.price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      hint: 'e.g. 12999',
                    ),
                  ],
                ),
              );
            }),

            OutlinedButton.icon(
              onPressed: _isPublishing ? null : _addTier,
              icon: const Icon(Icons.add),
              label: const Text('Add price tier'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
            ),

            _sectionTitle(
              'Set the ground rules',
              'Define the promotion deadline and location.',
            ),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Promotion deadline',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
              subtitle: Text(
                _deadline == null
                    ? 'No deadline selected'
                    : '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}',
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              trailing: OutlinedButton(
                onPressed: _selectDeadline,
                child: const Text('Select date'),
              ),
            ),

            _field('City / Commune', _city, hint: 'e.g. Alger Centre'),

            _field('Wilaya', _wilaya, hint: 'e.g. Alger'),

            _sectionTitle(
              'Delivery information',
              'Tell buyers how they can receive their products.',
            ),

            _field(
              'Delivery options',
              _delivery,
              hint: 'e.g. Home delivery or pickup',
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isPublishing ? null : _publishPromotion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _isPublishing
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.rocket_launch_outlined),
                label: Text(
                  _isUploading
                      ? 'Uploading image...'
                      : _isPublishing
                      ? 'Publishing...'
                      : 'Review and publish promotion',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Please review your product information before publishing.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierInput {
  final TextEditingController quantity = TextEditingController();
  final TextEditingController price = TextEditingController();

  void dispose() {
    quantity.dispose();
    price.dispose();
  }
}
