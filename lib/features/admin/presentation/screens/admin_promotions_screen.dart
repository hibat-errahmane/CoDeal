
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/admin/presentation/widgets/admin_widgets.dart';

class AdminPromotionsScreen extends StatelessWidget {
  final String adminId;

  const AdminPromotionsScreen({
    super.key,
    required this.adminId,
  });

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
        const SnackBar(
          content: Text(
            'This promotion was paused by its seller.',
          ),
        ),
      );
      return;
    }

    final hide = !hidden;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          hide ? 'Hide promotion?' : 'Restore promotion?',
        ),
        content: Text(
          hide
              ? 'This promotion will no longer be available to buyers.'
              : 'This promotion will become visible again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  hide ? Colors.red : AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(hide ? 'Hide' : 'Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('promotions')
          .doc(id)
          .update({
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
                ? 'Promotion hidden successfully.'
                : 'Promotion restored successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update promotion: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('promotions')
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const AdminEmptyState(
            message: 'Unable to load promotions. Check Firebase permissions.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        final promotions = snapshot.data?.docs ?? [];

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const AdminSectionTitle(
              title: 'Promotions Management',
              subtitle: 'Review and manage marketplace listings.',
            ),

            const SizedBox(height: 18),

            if (promotions.isEmpty)
              const AdminEmptyState(
                message: 'No promotions available.',
              ),

            for (final doc in promotions)
              _PromotionCard(
                id: doc.id,
                data: doc.data(),
                onToggle: () => _togglePromotion(
                  context,
                  doc.id,
                  doc.data(),
                ),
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
    final title = (data['title'] ?? 'Untitled promotion').toString();
    final seller = (data['seller'] ?? data['sellerId'] ?? 'Unknown seller')
        .toString();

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
                          errorBuilder: (_, __, ___) =>
                              _imagePlaceholder(),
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
                        'Seller: $seller',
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
                    'Category: ${data['category'] ?? 'Other'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),

                Text(
                  '${data['basePrice'] ?? 0} DZD',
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
                        ? 'Hidden by admin'
                        : sellerPaused
                            ? 'Paused by seller'
                            : 'Published',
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
                    label: Text(hidden ? 'Restore' : 'Hide'),
                    style: TextButton.styleFrom(
                      foregroundColor:
                          hidden ? AppColors.primary : Colors.red,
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
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.primary,
      ),
    );
  }
}
