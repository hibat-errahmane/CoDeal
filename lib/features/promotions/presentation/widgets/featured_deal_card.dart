import 'package:flutter/material.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/models/price_tier_model.dart';
import 'package:codeal/core/theme/app_colors.dart';

import 'package:codeal/features/promotions/presentation/widgets/promotion_image.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class FeaturedDealCard extends StatelessWidget {
  final PromotionModel promotion;

  final VoidCallback? onTap;

  final void Function(PriceTierModel tier)? onTierSelected;

  const FeaturedDealCard({
    super.key,
    required this.promotion,
    this.onTap,
    this.onTierSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),

        side: const BorderSide(color: AppColors.border),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Product image.
              PromotionImage(promotion: promotion, aspectRatio: 1.65),

              const SizedBox(height: 13),

              // Product title.
              Text(
                promotion.title,

                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 6),

              // Seller and location.
              Text(
                [
                  promotion.seller,
                  promotion.city,
                ].where((value) => value.isNotEmpty).join(' · '),

                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),

              const SizedBox(height: 15),

              // Display all price options.
              ...promotion.allPriceOptions.map((tier) {
                final isEnabled =
                    promotion.isAvailable && promotion.canSupportTier(tier);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),

                  child: PriceTierCard(
                    tier: tier,
                    basePrice: promotion.basePrice,
                    isEnabled: isEnabled,

                    onPressed: onTierSelected == null
                        ? onTap
                        : () {
                            onTierSelected!(tier);
                          },
                  ),
                );
              }),

              const SizedBox(height: 3),

              const Divider(color: AppColors.border),

              const SizedBox(height: 5),

              // Product information footer.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.sell_outlined,
                    size: 15,
                    color: AppColors.primary,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      [
                        promotion.condition,
                        l10n.unitsAvailableCount(promotion.availableStock),
                        promotion.delivery,
                      ].where((value) => value.isNotEmpty).join(' · '),

                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),

              if (promotion.isExpired) ...[
                const SizedBox(height: 8),

                Text(
                  l10n.promotionExpiredMessage,

                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ] else if (promotion.isOutOfStock) ...[
                const SizedBox(height: 8),

                Text(
                  l10n.outOfStockMessage,

                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
