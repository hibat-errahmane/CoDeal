import 'package:flutter/material.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/l10n/l10n.dart';

abstract final class BuyingGroupColors {
  static const canvas = Color(0xFFF5F7F4);
  static const white = Colors.white;
  static const ink = Color(0xFF1B2A24);
  static const muted = Color(0xFF718077);
  static const border = Color(0xFFE1E8E1);
  static const green = Color(0xFF146348);
  static const greenDark = Color(0xFF103E30);
  static const greenTint = Color(0xFFE8F2EB);
  static const greenLight = Color(0xFFE6F4EA);
  static const redTint = Color(0xFFFDE8E8);
  static const red = Color(0xFFD93025);
  static const amberTint = Color(0xFFFEF3D6);
  static const amber = Color(0xFFB45309);
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.backgroundColor = BuyingGroupColors.white,
    this.borderColor = BuyingGroupColors.border,
    this.borderRadius = 16,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            offset: Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                borderRadius: BorderRadius.circular(borderRadius),
                onTap: onTap,
                child: content,
              )
            : content,
      ),
    );
  }
}

class GroupDeadlineControl extends StatelessWidget {
  const GroupDeadlineControl({
    super.key,
    required this.enabled,
    required this.deadline,
    required this.onEnabledChanged,
    required this.onDeadlineChanged,
  });

  final bool enabled;
  final DateTime deadline;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<DateTime> onDeadlineChanged;

  Future<void> _chooseDeadline(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: deadline.isBefore(today) ? today : deadline,
      firstDate: today,
      lastDate: DateTime(today.year + 5, today.month, today.day),
    );
    if (selectedDate == null || !context.mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(deadline),
    );
    if (selectedTime == null || !context.mounted) return;

    final selectedDeadline = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    if (!selectedDeadline.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.chooseDeadlineInFuture)),
      );
      return;
    }

    onDeadlineChanged(selectedDeadline);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SurfaceCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.setGroupDeadline,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.optionalOffNoDeadline,
                      style: const TextStyle(
                        fontSize: 11,
                        color: BuyingGroupColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                activeThumbColor: BuyingGroupColors.green,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
          if (enabled) ...[
            const Divider(height: 16),
            Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.event_outlined,
                  color: BuyingGroupColors.green,
                ),
                title: Text(
                  l10n.deadlineDateTime,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                subtitle: Text(
                  formatGroupDeadline(
                    deadline,
                    noDeadlineLabel: context.l10n.noDeadline,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                  ),
                ),
                trailing: const Icon(
                  Icons.edit_calendar_outlined,
                  color: BuyingGroupColors.green,
                ),
                onTap: () => _chooseDeadline(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String formatGroupDeadline(
  DateTime? deadline, {
  required String noDeadlineLabel,
}) {
  if (deadline == null) return noDeadlineLabel;
  return '${deadline.day.toString().padLeft(2, '0')}/${deadline.month.toString().padLeft(2, '0')}/${deadline.year} · '
      '${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')}';
}

class GroupDeadlineLabel extends StatelessWidget {
  const GroupDeadlineLabel({super.key, required this.deadline});

  final DateTime? deadline;

  @override
  Widget build(BuildContext context) {
    final value = deadline;
    if (value == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: BuyingGroupColors.amberTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.event_outlined,
            size: 14,
            color: BuyingGroupColors.amber,
          ),
          const SizedBox(width: 5),
          Text(
            context.l10n.deadlineWithDate(
              formatGroupDeadline(
                value,
                noDeadlineLabel: context.l10n.noDeadline,
              ),
            ),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: BuyingGroupColors.amber,
            ),
          ),
        ],
      ),
    );
  }
}

class GroupStatusBadge extends StatelessWidget {
  const GroupStatusBadge({super.key, required this.status, this.label});

  final BuyingGroupStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String text;

    final l10n = context.l10n;
    switch (status) {
      case BuyingGroupStatus.open:
        bg = BuyingGroupColors.greenTint;
        fg = BuyingGroupColors.green;
        text = label ?? l10n.statusFormingLabel;
        break;
      case BuyingGroupStatus.targetReached:
        bg = BuyingGroupColors.greenLight;
        fg = BuyingGroupColors.greenDark;
        text = label ?? l10n.statusTargetReachedLabel;
        break;
      case BuyingGroupStatus.expired:
        bg = BuyingGroupColors.redTint;
        fg = BuyingGroupColors.red;
        text = label ?? l10n.filterExpired;
        break;
      case BuyingGroupStatus.cancelled:
        bg = BuyingGroupColors.redTint;
        fg = BuyingGroupColors.red;
        text = label ?? l10n.filterCancelled;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class DualProgressBar extends StatelessWidget {
  const DualProgressBar({
    super.key,
    required this.participantsCurrent,
    required this.participantsTarget,
    required this.unitsCurrent,
    required this.unitsTarget,
  });

  final int participantsCurrent;
  final int participantsTarget;
  final int unitsCurrent;
  final int unitsTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final partRatio =
        (participantsCurrent /
                (participantsTarget > 0 ? participantsTarget : 1))
            .clamp(0.0, 1.0);
    final unitRatio = (unitsCurrent / (unitsTarget > 0 ? unitsTarget : 1))
        .clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.participantsProgress(
                participantsCurrent,
                participantsTarget,
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: BuyingGroupColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: partRatio,
            minHeight: 6,
            backgroundColor: BuyingGroupColors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(
              BuyingGroupColors.green,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.committedUnitsProgress(unitsCurrent, unitsTarget),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: BuyingGroupColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: unitRatio,
            minHeight: 6,
            backgroundColor: BuyingGroupColors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(
              BuyingGroupColors.green,
            ),
          ),
        ),
      ],
    );
  }
}

class CoDealBottomNav extends StatelessWidget {
  const CoDealBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: BuyingGroupColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: l10n.navHome,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.search_outlined,
                activeIcon: Icons.search,
                label: l10n.navExplore,
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.group_outlined,
                activeIcon: Icons.group,
                label: l10n.navMyGroups,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: l10n.navProfile,
                selected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SellerBottomNav extends StatelessWidget {
  const SellerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: BuyingGroupColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.grid_view_outlined,
                activeIcon: Icons.grid_view_rounded,
                label: l10n.navDashboard,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.local_offer_outlined,
                activeIcon: Icons.local_offer,
                label: l10n.navPromotions,
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.group_outlined,
                activeIcon: Icons.group,
                label: l10n.navGroups,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.chat_bubble_outline,
                activeIcon: Icons.chat_bubble,
                label: l10n.navMessages,
                selected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavItem(
                icon: Icons.storefront_outlined,
                activeIcon: Icons.storefront,
                label: l10n.navBusiness,
                selected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? BuyingGroupColors.green : BuyingGroupColors.muted;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? activeIcon : icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
