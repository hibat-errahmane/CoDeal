import 'package:flutter/material.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/core/theme/app_colors.dart';

class PromotionImage extends StatelessWidget {
  final PromotionModel promotion;
  final double aspectRatio;
  final double borderRadius;

  const PromotionImage({
    super.key,
    required this.promotion,
    this.aspectRatio = 1.4,
    this.borderRadius = 12,
  });

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE6F1EB),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 42,
        color: AppColors.textGrey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget image;

    if (promotion.isAssetImage) {
      image = Image.asset(
        promotion.image,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _placeholder();
        },
      );
    } else if (promotion.isNetworkImage) {
      image = Image.network(
        promotion.image,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _placeholder();
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return Container(
            color: const Color(0xFFE6F1EB),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          );
        },
      );
    } else {
      image = _placeholder();
    }

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: image,
      ),
    );
  }
}
