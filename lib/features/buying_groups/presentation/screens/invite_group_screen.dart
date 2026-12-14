import 'package:flutter/material.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:flutter/services.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';

class InviteGroupScreen extends StatelessWidget {
  const InviteGroupScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    final remainingUnits = (group.targetQuantity - group.committedQuantity)
        .clamp(0, group.targetQuantity);
    final link = 'codeal.example/g/${group.id}';

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          context.l10n.inviteYourPeople,
          style: const TextStyle(
            color: BuyingGroupColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: BuyingGroupColors.ink),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: BuyingGroupColors.greenTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_outlined,
                color: BuyingGroupColors.green,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              context.l10n.betterTogether,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.greenDark,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              context.l10n.inviteGroupBody(
                remainingUnits,
                group.targetQuantity,
                group.unitPrice.toStringAsFixed(0),
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: BuyingGroupColors.muted,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 20),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image(
                        image: promotionImageProvider(promotion?.image ?? ''),
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 44,
                          height: 44,
                          color: BuyingGroupColors.greenTint,
                          child: const Icon(
                            Icons.headphones,
                            color: BuyingGroupColors.green,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            promotion?.productName ?? group.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: BuyingGroupColors.ink,
                            ),
                          ),
                          Text(
                            '${promotion?.sellerName ?? 'Verdant Market'} ✓',
                            style: const TextStyle(
                              fontSize: 11,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          Text(
                            '${group.targetQuantity}+ group units · ${group.unitPrice} DZD / u',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: BuyingGroupColors.greenDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${group.activeParticipantCount} people · goal ${group.targetParticipants} · ${group.committedQuantity}/${group.targetQuantity} units',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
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
          const SizedBox(height: 20),

          const Text(
            'Your group invite link',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: BuyingGroupColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.link,
                  size: 18,
                  color: BuyingGroupColors.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    link,
                    style: const TextStyle(
                      fontSize: 13,
                      color: BuyingGroupColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: link));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.inviteLinkCopied)),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              label: Text(
                context.l10n.copyLink,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Center(
            child: Text(
              'Or invite with',
              style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ShareChannel(
                icon: Icons.chat_bubble_outline,
                label: context.l10n.messagesAction,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.openingMessages)),
                  );
                },
              ),
              _ShareChannel(
                icon: Icons.email_outlined,
                label: context.l10n.emailAction,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.openingEmail)),
                  );
                },
              ),
              _ShareChannel(
                icon: Icons.share_outlined,
                label: context.l10n.shareAction,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.openingShareOptions)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Both targets are required. Buyers settle directly with sellers outside CoDeal.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: BuyingGroupColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareChannel extends StatelessWidget {
  const _ShareChannel({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: BuyingGroupColors.border),
              ),
              child: Icon(icon, color: BuyingGroupColors.greenDark, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: BuyingGroupColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
