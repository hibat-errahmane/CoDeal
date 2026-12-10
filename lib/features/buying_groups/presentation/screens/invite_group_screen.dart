import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';
import 'package:codeal/l10n/l10n.dart';

class InviteGroupScreen extends StatelessWidget {
  const InviteGroupScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          l10n.inviteYourPeople,
          style: TextStyle(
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
              l10n.greatSoundShared,
              textAlign: TextAlign.center,
              style: TextStyle(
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
              l10n.moreUnitsReachTier(
                remainingUnits,
                group.targetQuantity,
                formatPrice(group.unitPrice, l10n.dzdCurrency),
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

          // Group card preview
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
                            '${promotion?.sellerName ?? l10n.defaultSellerName} ✓',
                            style: const TextStyle(
                              fontSize: 11,
                              color: BuyingGroupColors.muted,
                            ),
                          ),
                          Text(
                            l10n.groupTierPrice(
                              group.targetQuantity,
                              formatPrice(group.unitPrice, l10n.dzdCurrency),
                            ),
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
                  l10n.groupPeopleGoalUnits(
                    group.activeParticipantCount,
                    group.targetParticipants,
                    group.committedQuantity,
                    group.targetQuantity,
                  ),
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

          // Invite link
          Text(
            l10n.groupInviteLink,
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
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.inviteLinkCopied)));
              },
              icon: const Icon(Icons.copy, size: 18),
              label: Text(
                l10n.copyLink,
                style: TextStyle(fontWeight: FontWeight.w700),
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

          // Share options
          Center(
            child: Text(
              l10n.orInviteWith,
              style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ShareChannel(
                icon: Icons.chat_bubble_outline,
                label: l10n.messages,
                onTap: () {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.openingMessages)));
                },
              ),
              _ShareChannel(
                icon: Icons.email_outlined,
                label: l10n.email,
                onTap: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.openingEmail)));
                },
              ),
              _ShareChannel(
                icon: Icons.share_outlined,
                label: l10n.more,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.openingShareOptions)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              l10n.groupInvitePolicy,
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
