import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';

class GroupChatScreen extends StatefulWidget {
  const GroupChatScreen({super.key, required this.group, this.promotion});

  final BuyingGroup group;
  final SellerPromotion? promotion;

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController _controller = TextEditingController();
  late final List<GroupChatMessage> _localMessages;

  @override
  void initState() {
    super.initState();
    _localMessages = [
      GroupChatMessage(
        id: 'msg_welcome',
        senderId: 'system',
        senderName: 'System',
        text: 'Welcome to the group chat! Coordinate orders, delivery, and questions here.',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        isSystem: true,
      ),
      GroupChatMessage(
        id: 'msg_member_1',
        senderId: 'member_1',
        senderName: 'Amine',
        text: 'Hello everyone! Glad we are close to unlocking the next discount tier.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        isSystem: false,
      ),
      GroupChatMessage(
        id: 'msg_member_2',
        senderId: 'member_2',
        senderName: 'Sarah',
        text: 'Hi Amine! Same here, I just placed an order to help reach the goal.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
        isSystem: false,
      ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final newMsg = GroupChatMessage(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      senderId: 'local_user',
      senderName: 'You',
      text: text,
      timestamp: DateTime.now(),
      isSystem: false,
    );
    setState(() {
      _localMessages.add(newMsg);
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = widget.group;
    const currentUserId = 'local_user';
    final messages = _localMessages;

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
              l10n.backToGroupDetails(group.activeParticipantCount),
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
                    child: Image(
                      image: promotionImageProvider(
                        widget.promotion?.image ?? '',
                      ),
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
                          '${widget.promotion?.sellerName ?? group.creatorName} ✓',
                          style: const TextStyle(
                            fontSize: 11,
                            color: BuyingGroupColors.muted,
                          ),
                        ),
                        Text(
                          '${group.targetQuantity}+ group units · ${formatPrice(group.unitPrice, context.l10n.dzdCurrency)} / unit',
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
                  if (messages.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          l10n.noMessagesYet,
                          style: const TextStyle(
                            color: BuyingGroupColors.muted,
                          ),
                        ),
                      ),
                    )
                  else
                    for (final msg in messages)
                      _buildMessageBubble(
                        msg,
                        isMine: msg.senderId == currentUserId,
                      ),

                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      l10n.groupChatNotice,
                      style: const TextStyle(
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
                        decoration: InputDecoration(
                          hintText: l10n.messageYourGroupHint,
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: BuyingGroupColors.muted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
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
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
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
