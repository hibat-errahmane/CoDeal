import 'package:flutter/material.dart';

import 'package:codeal/features/promotions/data/models/price_tier_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/l10n/l10n.dart';

// Shared price formatting.
String formatPrice(num price, String currency) {
  final parts = price.toStringAsFixed(2).split('.');

  final integer = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ' ',
  );

  if (parts.last == '00') {
    return '\u2066$integer $currency\u2069';
  }

  return '\u2066$integer.${parts.last} $currency\u2069';
}

class PriceTierCard extends StatelessWidget {
  final PriceTierModel tier;
  final double basePrice;

  final bool isSelected;
  final bool isEnabled;
  final bool compact;

  final String? buttonLabel;
  final VoidCallback? onPressed;

  const PriceTierCard({
    super.key,
    required this.tier,
    required this.basePrice,
    this.isSelected = false,
    this.isEnabled = true,
    this.compact = false,
    this.buttonLabel,
    this.onPressed,
  });

  static const Color lightGreen = Color(0xFFE6F1EB);

  Widget _informationRow(String label, String value, {bool highlight = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: compact ? 10 : 12,
              color: AppColors.textGrey,
            ),
          ),
        ),

        const SizedBox(width: 5),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.w600,
              color: highlight ? AppColors.primary : AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final savings = tier.savingsPerUnit(basePrice);

    final label = tier.isBuyAlone
        ? l10n.buyAlone
        : l10n.groupUnitsLabel(tier.minQuantity);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 8 : 13),

      decoration: BoxDecoration(
        color: isSelected ? lightGreen : Colors.white,

        borderRadius: BorderRadius.circular(10),

        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),

              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.primary,
                ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            formatPrice(tier.pricePerUnit, l10n.dzdCurrency),

            style: TextStyle(
              fontSize: compact ? 16 : 20,
              fontWeight: FontWeight.w800,

              color: tier.isBuyAlone ? AppColors.textDark : AppColors.primary,
            ),
          ),

          const SizedBox(height: 5),

          _informationRow(
            l10n.totalGroupQuantity,
            '${tier.minQuantity} ${tier.minQuantity == 1 ? l10n.unitSingular : l10n.unitPlural}',
          ),

          const SizedBox(height: 4),

          _informationRow(
            l10n.savingsPerUnit,
            savings > 0
                ? formatPrice(savings, l10n.dzdCurrency)
                : l10n.noSavings,
            highlight: savings > 0,
          ),

          const SizedBox(height: 4),

          _informationRow(
            l10n.unitPrice,
            formatPrice(tier.pricePerUnit, l10n.dzdCurrency),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            height: compact ? 30 : 39,

            child: ElevatedButton(
              onPressed: isEnabled ? onPressed : null,

              style: ElevatedButton.styleFrom(
                elevation: 0,

                backgroundColor: isSelected ? AppColors.primary : lightGreen,

                foregroundColor: isSelected ? Colors.white : AppColors.primary,

                padding: const EdgeInsets.symmetric(horizontal: 5),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),

              child: Text(
                !isEnabled
                    ? l10n.unavailable
                    : buttonLabel ??
                          (tier.isBuyAlone
                              ? l10n.chooseThisDeal
                              : l10n.joinGroup),

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: compact ? 10 : 12,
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
