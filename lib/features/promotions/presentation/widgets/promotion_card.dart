import 'package:flutter/material.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/models/price_tier_model.dart';
import 'package:codeal/core/theme/app_colors.dart';

import 'package:codeal/features/promotions/presentation/widgets/promotion_image.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class PromotionCard extends StatelessWidget {
  final PromotionModel promotion;

  final VoidCallback? onTap;

  final void Function(PriceTierModel tier)? onTierSelected;

  const PromotionCard({
    super.key,
    required this.promotion,
    this.onTap,
    this.onTierSelected,
  });

  PriceTierModel? get _bestGroupTier {
    final tiers = promotion.groupTiers;

    if (tiers.isEmpty) return null;

    return tiers.reduce(
      (first, second) =>
          first.pricePerUnit <= second.pricePerUnit ? first : second,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bestTier = _bestGroupTier;

    final canBuy = promotion.isAvailable;

    return Material(
      color: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: AppColors.border),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(8),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,

            children: [
              PromotionImage(
                promotion: promotion,
                aspectRatio: 1.15,
                borderRadius: 9,
              ),

              const SizedBox(height: 9),

              Text(
                promotion.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                promotion.seller,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,

                style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),

              const SizedBox(height: 10),

              PriceTierCard(
                tier: promotion.buyAloneTier,
                basePrice: promotion.basePrice,
                compact: true,
                isEnabled: canBuy,

                onPressed: onTierSelected == null
                    ? onTap
                    : () {
                        onTierSelected!(promotion.buyAloneTier);
                      },
              ),

              if (bestTier != null) ...[
                const SizedBox(height: 7),

                PriceTierCard(
                  tier: bestTier,
                  basePrice: promotion.basePrice,
                  compact: true,

                  isEnabled: canBuy && promotion.canSupportTier(bestTier),

                  onPressed: onTierSelected == null
                      ? onTap
                      : () {
                          onTierSelected!(bestTier);
                        },
                ),
              ],

              const SizedBox(height: 9),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 13,
                    color: AppColors.primary,
                  ),

                  const SizedBox(width: 4),

                  Expanded(
                    child: Text(
                      l10n.unitsAvailableCount(promotion.availableStock),

                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),

              if (promotion.city.isNotEmpty) ...[
                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.textGrey,
                    ),

                    const SizedBox(width: 4),

                    Expanded(
                      child: Text(
                        promotion.city,

                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
