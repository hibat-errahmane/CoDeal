import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';

class LeaveGroupConfirmationDialog extends StatelessWidget {
  const LeaveGroupConfirmationDialog({
    super.key,
    required this.group,
    required this.userQuantity,
    required this.onConfirmLeave,
  });

  final BuyingGroup group;
  final int userQuantity;
  final VoidCallback onConfirmLeave;

  static Future<bool?> show(
    BuildContext context, {
    required BuyingGroup group,
    required int userQuantity,
    required VoidCallback onConfirmLeave,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LeaveGroupConfirmationDialog(
        group: group,
        userQuantity: userQuantity,
        onConfirmLeave: onConfirmLeave,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final participantsBefore = group.activeParticipantCount;
    final participantsAfter = (participantsBefore - 1).clamp(0, group.targetParticipants);
    final unitsBefore = group.committedQuantity;
    final unitsAfter = (unitsBefore - userQuantity).clamp(0, group.targetQuantity);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BuyingGroupColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Leave this group?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.greenDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your $userQuantity committed units will be released. Your place and agreed price will not be reserved. You can leave only while the group is Forming.',
              style: const TextStyle(
                fontSize: 14,
                color: BuyingGroupColors.ink,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BuyingGroupColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BuyingGroupColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'After leaving ${group.name}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.greenDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Participants $participantsBefore/${group.targetParticipants} → $participantsAfter/${group.targetParticipants}',
                    style: const TextStyle(fontSize: 13, color: BuyingGroupColors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Committed units $unitsBefore/${group.targetQuantity} → $unitsAfter/${group.targetQuantity}',
                    style: const TextStyle(fontSize: 13, color: BuyingGroupColors.ink),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Both targets will still be required.',
                    style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: BuyingGroupColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Stay in group',
                  style: TextStyle(
                    color: BuyingGroupColors.greenDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                  onConfirmLeave();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BuyingGroupColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Leave and release $userQuantity units',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IncreaseQuantityDialog extends StatelessWidget {
  const IncreaseQuantityDialog({
    super.key,
    required this.group,
    required this.userCurrentQuantity,
    required this.additionalQuantity,
    required this.onConfirmIncrease,
  });

  final BuyingGroup group;
  final int userCurrentQuantity;
  final int additionalQuantity;
  final VoidCallback onConfirmIncrease;

  static Future<bool?> show(
    BuildContext context, {
    required BuyingGroup group,
    required int userCurrentQuantity,
    int additionalQuantity = 2,
    required VoidCallback onConfirmIncrease,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => IncreaseQuantityDialog(
        group: group,
        userCurrentQuantity: userCurrentQuantity,
        additionalQuantity: additionalQuantity,
        onConfirmIncrease: onConfirmIncrease,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final newQuantity = userCurrentQuantity + additionalQuantity;
    final currentGroupUnits = group.committedQuantity;
    final newGroupUnits = currentGroupUnits + additionalQuantity;
    final newSubtotal = newQuantity * group.unitPrice;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BuyingGroupColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Increase your quantity?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.greenDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${group.name} · Capacity full\nParticipants ${group.activeParticipantCount}/${group.targetParticipants} · Units $currentGroupUnits/${group.targetQuantity}',
              style: const TextStyle(fontSize: 13, color: BuyingGroupColors.muted),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BuyingGroupColors.greenTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your quantity: $userCurrentQuantity → $newQuantity units',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: BuyingGroupColors.greenDark),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Group units: $currentGroupUnits → $newGroupUnits/${group.targetQuantity}',
                    style: const TextStyle(fontSize: 13, color: BuyingGroupColors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Target tier: ${group.unitPrice} DZD/unit',
                    style: const TextStyle(fontSize: 13, color: BuyingGroupColors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'New committed total: $newSubtotal DZD',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: BuyingGroupColors.greenDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Participant capacity remains exactly ${group.targetParticipants}.',
                    style: const TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Whole quantities only. Reserve the additional units only if stock is still available. If stock changes, keep the original commitment and retry.',
              style: TextStyle(fontSize: 13, color: BuyingGroupColors.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                  onConfirmIncrease();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BuyingGroupColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Confirm $newQuantity units · both targets reached',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Keep $userCurrentQuantity units',
                  style: const TextStyle(color: BuyingGroupColors.green, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConnectionLostDialog extends StatelessWidget {
  const ConnectionLostDialog({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  static Future<void> show(BuildContext context, {required VoidCallback onRetry}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConnectionLostDialog(onRetry: onRetry),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BuyingGroupColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Connection lost',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: BuyingGroupColors.greenDark,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'I couldn\'t refresh the group. Your last saved commitment is unchanged. Check your connection and try again.',
              style: TextStyle(fontSize: 14, color: BuyingGroupColors.ink, height: 1.4),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BuyingGroupColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BuyingGroupColors.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No duplicate requests',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: BuyingGroupColors.greenDark),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Retry uses the same request. Joining twice cannot create two memberships or duplicate orders.',
                    style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onRetry();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: BuyingGroupColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Retry group refresh', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: BuyingGroupColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Keep last saved view', style: TextStyle(color: BuyingGroupColors.ink, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
