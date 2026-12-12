import 'package:flutter/material.dart';

import 'package:codeal/features/promotions/data/models/price_tier_model.dart';
import 'package:codeal/core/theme/app_colors.dart';

String formatPrice(num price, [String currency = 'DA']) {
  final parts = price.toStringAsFixed(2).split('.');

  final integer = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ' ',
  );

  final value = parts.last == '00' ? integer : '$integer.${parts.last}';
  return '\u2066$value $currency\u2069';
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
    final savings = tier.savingsPerUnit(basePrice);

    final label = tier.isBuyAlone
        ? 'Buy alone'
        : '${tier.minQuantity}+ group units';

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
            formatPrice(tier.pricePerUnit),

            style: TextStyle(
              fontSize: compact ? 16 : 20,
              fontWeight: FontWeight.w800,

              color: tier.isBuyAlone ? AppColors.textDark : AppColors.primary,
            ),
          ),

          const SizedBox(height: 5),

          _informationRow(
            'Total group quantity',
            '${tier.minQuantity} '
                '${tier.minQuantity == 1 ? 'unit' : 'units'}',
          ),

          const SizedBox(height: 4),

          _informationRow(
            'Savings per unit',
            savings > 0 ? formatPrice(savings) : 'No savings',
            highlight: savings > 0,
          ),

          const SizedBox(height: 4),

          _informationRow('Unit price', formatPrice(tier.pricePerUnit)),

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
                    ? 'Unavailable'
                    : buttonLabel ??
                          (tier.isBuyAlone ? 'Choose this deal' : 'Join group'),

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
