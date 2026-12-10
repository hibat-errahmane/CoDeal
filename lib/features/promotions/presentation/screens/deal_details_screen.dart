import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_group_detail_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/create_buying_group_screen.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/models/price_tier_model.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repository.dart';
import 'package:codeal/core/theme/app_colors.dart';

import 'package:codeal/features/promotions/presentation/widgets/promotion_image.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';

import 'package:codeal/features/saved_promotions/logic/saved_promotions_cubit.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_state.dart';

class DealDetailsScreen extends StatefulWidget {
  final PromotionModel promotion;
  final PriceTierModel? initialTier;

  final void Function(PromotionModel promotion, PriceTierModel tier)?
  onTierSelected;

  const DealDetailsScreen({
    super.key,
    required this.promotion,
    this.initialTier,
    this.onTierSelected,
  });

  @override
  State<DealDetailsScreen> createState() => _DealDetailsScreenState();
}

class _DealDetailsScreenState extends State<DealDetailsScreen> {
  static const Color lightGreen = Color(0xFFE6F1EB);

  late final Stream<PromotionModel> _promotionStream;

  late int _selectedQuantity;

  @override
  void initState() {
    super.initState();

    _selectedQuantity = widget.initialTier?.minQuantity ?? 1;

    _promotionStream = PromotionRepository.getInstance().watchPromotionById(
      widget.promotion.id,
    );
  }

  String _formatDeadline(DateTime? deadline) {
    if (deadline == null) {
      return 'Not specified';
    }

    final date = deadline.toLocal();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} at $hour:$minute';
  }

  String _remainingTime(DateTime? deadline) {
    if (deadline == null) {
      return 'No deadline specified';
    }

    final remaining = deadline.difference(DateTime.now());

    if (remaining.isNegative || remaining == Duration.zero) {
      return 'Promotion expired';
    }

    if (remaining.inDays > 0) {
      return '${remaining.inDays} days left';
    }

    if (remaining.inHours > 0) {
      return '${remaining.inHours} hours left';
    }

    if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes} minutes left';
    }

    return 'Less than one minute left';
  }

  void _selectTier(PromotionModel promotion, PriceTierModel tier) {
    setState(() {
      _selectedQuantity = tier.minQuantity;
    });

    widget.onTierSelected?.call(promotion, tier);
  }

  Future<void> _savePromotion(PromotionModel promotion) async {
    final authState = context.read<AuthCubit>().state;

    if (authState is! AuthSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to save promotions.')),
      );
      return;
    }

    final cubit = context.read<SavedPromotionsCubit>();

    await cubit.savePromotion(promotion, authState.user.uid);

    if (!mounted) return;

    final currentState = cubit.state;

    final message = currentState is SavedPromotionsError
        ? 'Unable to save promotion: ${currentState.message}'
        : 'Promotion saved successfully!';

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        leading: IconButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),

          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        ),

        title: const Text(
          'Deal details',

          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ),

      body: SafeArea(
        child: StreamBuilder<PromotionModel>(
          stream: _promotionStream,
          initialData: widget.promotion,

          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Unable to load this promotion.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final promotion = snapshot.data;

            if (promotion == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      PromotionImage(
                        promotion: promotion,
                        aspectRatio: 1.25,
                        borderRadius: 14,
                      ),

                      const SizedBox(height: 20),

                      _buildProductInformation(promotion),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _savePromotion(promotion);
                          },
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: const Text('Save promotion'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildProductSpecifications(promotion),

                      const SizedBox(height: 18),

                      _buildDeadline(promotion),

                      const SizedBox(height: 24),

                      _buildPriceOptions(promotion),

                      const SizedBox(height: 24),

                      _buildGroupActions(promotion),

                      const SizedBox(height: 24),

                      _buildAssociatedGroups(promotion),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // PRODUCT INFORMATION

  Widget _buildProductInformation(PromotionModel promotion) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          promotion.category.toUpperCase(),

          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          promotion.title,

          style: const TextStyle(
            fontSize: 27,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            const Icon(
              Icons.storefront_outlined,
              size: 17,
              color: AppColors.primary,
            ),

            const SizedBox(width: 6),

            Expanded(
              child: Text(
                promotion.seller,

                style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (promotion.maximumSavings > 0)
          Text(
            'Save up to '
            '${promotion.maximumSavingsPercentage.toStringAsFixed(0)}%'
            ' when you buy together.',

            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

        const SizedBox(height: 18),

        const Text(
          'About this product',

          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          promotion.description.isEmpty
              ? 'No description available.'
              : promotion.description,

          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: AppColors.textGrey,
          ),
        ),
      ],
    );
  }

  // PRODUCT SPECIFICATIONS

  Widget _buildProductSpecifications(PromotionModel promotion) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _informationBox(
                'Condition',
                promotion.condition,
                Icons.sell_outlined,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _informationBox(
                'Location',
                promotion.city,
                Icons.location_on_outlined,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _informationBox(
                'Stock',
                '${promotion.availableStock} units',
                Icons.inventory_2_outlined,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _informationBox(
                'Delivery',
                promotion.delivery,
                Icons.local_shipping_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _informationBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),

              const SizedBox(width: 5),

              Expanded(
                child: Text(
                  label,

                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          Text(
            value.isEmpty ? 'Not specified' : value,

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  // PROMOTION DEADLINE

  Widget _buildDeadline(PromotionModel promotion) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.access_time,
            color: promotion.isExpired ? Colors.red : AppColors.primary,
            size: 24,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Promotion deadline',

                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),

                const SizedBox(height: 5),

                Text(
                  _formatDeadline(promotion.deadline),

                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _remainingTime(promotion.deadline),

                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,

                    color: promotion.isExpired ? Colors.red : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PRICE TIERS

  Widget _buildPriceOptions(PromotionModel promotion) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Choose a group-buying option',

          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),

        const SizedBox(height: 7),

        const Text(
          'The more units a group commits to, '
          'the lower the price may be.',

          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: AppColors.textGrey,
          ),
        ),

        const SizedBox(height: 16),

        ...promotion.allPriceOptions.map((tier) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),

            child: PriceTierCard(
              tier: tier,
              basePrice: promotion.basePrice,

              isSelected: _selectedQuantity == tier.minQuantity,

              isEnabled:
                  promotion.isAvailable && promotion.canSupportTier(tier),

              buttonLabel: 'Choose this deal',

              onPressed: () {
                if (promotion.isAvailable) {
                  _selectTier(promotion, tier);
                }
              },
            ),
          );
        }),

        if (!promotion.isAvailable)
          const Text(
            'This promotion is currently unavailable.',

            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
          ),

        const SizedBox(height: 6),

        const Text(
          'Group prices depend on the required '
          'quantity being reached.',

          style: TextStyle(fontSize: 12, color: AppColors.textGrey),
        ),
      ],
    );
  }

  Widget _buildGroupActions(PromotionModel promotion) {
    final canCreateGroup =
        promotion.isAvailable && promotion.groupTiers.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: canCreateGroup
              ? () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => CreateBuyingGroupScreen(
                      initialPromotionId: promotion.id,
                    ),
                  ),
                )
              : null,
          icon: const Icon(Icons.group_add_outlined),
          label: const Text('Create a group with this promotion'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.border,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        if (!canCreateGroup) ...[
          const SizedBox(height: 8),
          Text(
            promotion.isAvailable
                ? 'This promotion has no group quantity tiers.'
                : 'This promotion is currently unavailable for group creation.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _openPromotionGroups(promotion),
          icon: const Icon(Icons.groups_outlined),
          label: const Text('View group activity'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: const BorderSide(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildAssociatedGroups(PromotionModel promotion) {
    final groupRepository = context.watch<BuyingGroupCubit>();
    final associatedGroups = groupRepository.groups
        .where((group) => group.promotionId == promotion.id)
        .toList(growable: false);
    final preview = associatedGroups.take(3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Buying groups for this promotion',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (associatedGroups.length > 3)
              TextButton(
                onPressed: () => _openPromotionGroups(promotion),
                child: Text('See all (${associatedGroups.length})'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (groupRepository.isLoading && associatedGroups.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else if (associatedGroups.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'No groups have started for this promotion yet.',
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
          )
        else
          for (final group in preview) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          BuyingGroupDetailScreen(groupId: group.id),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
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
                                group.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GroupStatusBadge(
                              status: group.statusAt(
                                groupRepository.currentTime,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DualProgressBar(
                          participantsCurrent: group.activeParticipantCount,
                          participantsTarget: group.targetParticipants,
                          unitsCurrent: group.committedQuantity,
                          unitsTarget: group.targetQuantity,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
      ],
    );
  }

  void _openPromotionGroups(PromotionModel promotion) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BuyingGroupsScreen(promotionId: promotion.id),
      ),
    );
  }
}
