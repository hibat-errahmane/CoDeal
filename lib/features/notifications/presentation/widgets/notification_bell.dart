import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/notifications/logic/notifications_cubit.dart';
import 'package:codeal/features/notifications/logic/notifications_state.dart';
import 'package:codeal/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:codeal/l10n/l10n.dart';

/// Bell icon with the unread count. Tapping it opens [NotificationsScreen].
///
/// If no [NotificationsCubit] is available (for example in widget tests that
/// build a single screen), it shows a plain bell without a badge.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.color, this.size});

  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    NotificationsCubit? cubit;
    try {
      cubit = context.read<NotificationsCubit>();
    } on ProviderNotFoundException {
      cubit = null;
    }

    final tooltip = context.l10n.notifications;
    if (cubit == null) {
      return IconButton(
        tooltip: tooltip,
        icon: Icon(Icons.notifications_none, color: color, size: size),
        onPressed: () => ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(context.l10n.noNewNotifications)),
        ),
      );
    }

    return BlocBuilder<NotificationsCubit, NotificationsState>(
      bloc: cubit,
      buildWhen: (a, b) => a.unreadCount != b.unreadCount,
      builder: (context, state) {
        final count = state.unreadCount;
        return IconButton(
          tooltip: tooltip,
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) => const NotificationsScreen(),
            ),
          ),
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text(count > 99 ? '99+' : '$count'),
            child: Icon(
              count > 0 ? Icons.notifications : Icons.notifications_none,
              color: color,
              size: size,
            ),
          ),
        );
      },
    );
  }
}
