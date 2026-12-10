import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class AdminPromotionsScreen extends StatelessWidget {
  final String adminId;

  const AdminPromotionsScreen({super.key, required this.adminId});

  Future<void> _togglePromotion(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
  ) async {
    final hidden = data['moderationStatus'] == 'hidden';

    // Do not accidentally reactivate a promotion
    // that the seller has independently paused.
    if (!hidden && data['isActive'] == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminPromotionPausedBySeller)),
      );
      return;
    }

    final hide = !hidden;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          hide
              ? ctx.l10n.adminHidePromotionQuestion
              : ctx.l10n.adminRestorePromotionQuestion,
        ),
        content: Text(
          hide
              ? ctx.l10n.adminPromotionHiddenExplanation
              : ctx.l10n.adminPromotionRestoredExplanation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: hide ? Colors.red : AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(hide ? ctx.l10n.adminHide : ctx.l10n.adminRestore),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await FirebaseFirestore.instance.collection('promotions').doc(id).update({
        'isActive': !hide,
        'moderationStatus': hide ? 'hidden' : 'active',
        'moderatedBy': adminId,
        'moderatedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hide
                ? context.l10n.adminPromotionHiddenSuccess
                : context.l10n.adminPromotionRestoredSuccess,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.adminUnableToUpdatePromotion(e.toString()),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('promotions').snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AdminEmptyState(message: l10n.adminUnableToLoadPromotions);
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final promotions = snapshot.data?.docs ?? [];

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AdminSectionTitle(
              title: l10n.adminPromotionsManagement,
              subtitle: l10n.adminReviewPromotionsSubtitle,
            ),

            const SizedBox(height: 18),

            if (promotions.isEmpty)
              AdminEmptyState(message: l10n.adminNoPromotions),

            for (final doc in promotions)
              _PromotionCard(
                id: doc.id,
                data: doc.data(),
                onToggle: () => _togglePromotion(context, doc.id, doc.data()),
              ),
          ],
        );
      },
    );
  }
}

class _PromotionCard extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;
  final VoidCallback onToggle;

  const _PromotionCard({
    required this.id,
    required this.data,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = (data['title'] ?? l10n.adminUnknownPromotion).toString();
    final seller =
        (data['seller'] ?? data['sellerId'] ?? l10n.adminUnknownSeller)
            .toString();
    final basePrice = data['basePrice'];

    final hidden = data['moderationStatus'] == 'hidden';
    final sellerPaused = data['isActive'] == false && !hidden;

    final image = (data['image'] ?? data['imageUrl'] ?? '').toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: image.startsWith('http')
                      ? Image.network(
                          image,
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        )
                      : _imagePlaceholder(),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.adminSellerValue(seller),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.adminCategoryValue(
                      (data['category'] ?? l10n.adminOtherCategory).toString(),
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),

                Text(
                  basePrice is num
                      ? formatPrice(basePrice, l10n.dzdCurrency)
                      : '${basePrice ?? 0} ${l10n.dzdCurrency}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Text(
                    hidden
                        ? l10n.adminHiddenByAdmin
                        : sellerPaused
                        ? l10n.adminPausedBySeller
                        : l10n.adminPublished,
                    style: TextStyle(
                      color: hidden || sellerPaused
                          ? Colors.red
                          : AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                if (!sellerPaused)
                  TextButton.icon(
                    onPressed: onToggle,
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    label: Text(hidden ? l10n.adminRestore : l10n.adminHide),
                    style: TextButton.styleFrom(
                      foregroundColor: hidden ? AppColors.primary : Colors.red,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 65,
      height: 65,
      color: const Color(0xFFE6F1EB),
      child: const Icon(Icons.image_outlined, color: AppColors.primary),
    );
  }
}
