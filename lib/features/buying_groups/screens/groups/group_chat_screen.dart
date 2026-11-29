import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/buying_group.dart';
import '../../models/seller_promotion.dart';
import '../../repositories/buying_group_repository.dart';
import '../../repositories/seller_promotion_repository.dart';
import '../../widgets/buying_group_components.dart';

class GroupChatScreen extends StatefulWidget {
  const GroupChatScreen({super.key, required this.groupId, this.promotion});

  final String groupId;
  final SellerPromotion? promotion;

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    try {
      await context.read<BuyingGroupRepository>().sendChatMessage(
        groupId: widget.groupId,
        text: text,
      );
      if (mounted) _controller.clear();
    } on GroupActionException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<BuyingGroupRepository>();
    final group = repo.findById(widget.groupId);
    if (group == null) {
      return const Scaffold(body: Center(child: Text('Group not found')));
    }

    final currentUserId = repo.currentActor.id;
    final promo =
        widget.promotion ??
        context.read<SellerPromotionRepository>().findById(group.promotionId);
    final isSeller = promo?.sellerId == currentUserId;
    if (group.participantFor(currentUserId) == null && !isSeller) {
      return Scaffold(
        backgroundColor: BuyingGroupColors.canvas,
        appBar: AppBar(
          title: Text(group.name),
          backgroundColor: Colors.white,
          foregroundColor: BuyingGroupColors.ink,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Join this group to access its chat.',
              textAlign: TextAlign.center,
              style: TextStyle(color: BuyingGroupColors.muted),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              group.name,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${group.activeParticipantCount} participant · Back to group details',
              style: const TextStyle(
                color: BuyingGroupColors.muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: BuyingGroupColors.ink),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top pinned product card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BuyingGroupColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      widget.promotion?.image ?? 'assets/images/headphones.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44,
                        height: 44,
                        color: BuyingGroupColors.greenTint,
                        child: const Icon(
                          Icons.shopping_bag,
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
                          widget.promotion?.productName ?? group.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: BuyingGroupColors.ink,
                          ),
                        ),
                        Text(
                          '${widget.promotion?.sellerName ?? 'Verdant Market'} ✓',
                          style: const TextStyle(
                            fontSize: 11,
                            color: BuyingGroupColors.muted,
                          ),
                        ),
                        Text(
                          '${group.targetQuantity}+ group units · ${group.unitPrice} DZD / unit',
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
            ),

            // Chat area
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: const Text(
                        'OCTOBER 21, 2026',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                    ),
                  ),
                  // Welcome bubble
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: BuyingGroupColors.greenTint,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.group_outlined,
                          color: BuyingGroupColors.green,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Welcome to ${group.name}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: BuyingGroupColors.greenDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'You created this group. You are committed with ${group.participantFor(currentUserId)?.quantity ?? 2} of ${group.targetQuantity} units. Invite others to commit the remaining units and unlock ${group.unitPrice} DZD per unit for everyone.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BuyingGroupColors.ink,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Messages list
                  for (final msg in group.messages)
                    _buildMessageBubble(
                      msg,
                      isMine: msg.senderId == currentUserId,
                    ),

                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Only participants in this group can see this chat.',
                      style: TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom input bar
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add, color: BuyingGroupColors.muted),
                    onPressed: () {},
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: BuyingGroupColors.canvas,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: BuyingGroupColors.border),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'Message your group...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: BuyingGroupColors.muted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(
                      Icons.send,
                      color: BuyingGroupColors.green,
                    ),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(GroupChatMessage msg, {required bool isMine}) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? BuyingGroupColors.green : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isMine ? null : Border.all(color: BuyingGroupColors.border),
        ),
        child: Column(
          crossAxisAlignment: isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!isMine)
              Text(
                msg.senderName,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.muted,
                ),
              ),
            Text(
              msg.text,
              style: TextStyle(
                fontSize: 13,
                color: isMine ? Colors.white : BuyingGroupColors.ink,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
