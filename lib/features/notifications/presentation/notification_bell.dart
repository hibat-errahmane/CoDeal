import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/l10n/l10n.dart';

import '../data/app_notification.dart';
import '../data/notification_repository.dart';

class NotificationBell extends StatelessWidget {
  final String userId;
  final Color? iconColor;
  final NotificationStore? repository;
  final Stream<List<AppNotification>>? notificationsStream;
  final Future<void> Function(String id)? onMarkRead;
  final Future<void> Function()? onMarkAllRead;
  const NotificationBell({
    super.key,
    required this.userId,
    this.iconColor,
    this.repository,
    this.notificationsStream,
    this.onMarkRead,
    this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    final canUseFirebase = repository != null || Firebase.apps.isNotEmpty;
    if (!canUseFirebase) {
      return IconButton(
        tooltip: context.l10n.notifications,
        icon: Icon(
          Icons.notifications_outlined,
          color: iconColor ?? AppColors.primary,
        ),
        onPressed: () => _showNotificationsSheet(context, repository),
      );
    }
    NotificationStore repo;
    try {
      repo = repository ?? NotificationRepository();
    } catch (_) {
      return IconButton(
        tooltip: context.l10n.notifications,
        icon: Icon(
          Icons.notifications_outlined,
          color: iconColor ?? AppColors.primary,
        ),
        onPressed: () {},
      );
    }
    return StreamBuilder<List<AppNotification>>(
      stream: repo.watchNotifications(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return IconButton(
            tooltip: context.l10n.notifications,
            icon: Icon(
              Icons.notifications_outlined,
              color: iconColor ?? AppColors.primary,
            ),
            onPressed: () => _showNotificationsSheet(context, repo),
          );
        }
        final items = snapshot.data ?? const <AppNotification>[];
        final unread = items.where((n) => !n.isRead).length;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: context.l10n.notifications,
              icon: Icon(
                Icons.notifications_outlined,
                color: iconColor ?? AppColors.primary,
              ),
              onPressed: () => _showNotificationsSheet(context, repo),
            ),
            if (unread > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showNotificationsSheet(BuildContext context, NotificationStore? repo) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _NotificationsSheet(userId: userId, repository: repo);
      },
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  final String userId;
  final NotificationStore? repository;
  const _NotificationsSheet({required this.userId, required this.repository});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.62,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE2DD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.notifications,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: repository == null
                        ? null
                        : () => repository!.markAllRead(userId),
                    child: Text(
                      l10n.markAllAsRead,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: repository == null
                    ? _EmptyNotifications()
                    : StreamBuilder<List<AppNotification>>(
                        stream: repository!.watchNotifications(userId),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            );
                          }
                          final items =
                              snapshot.data ?? const <AppNotification>[];
                          if (items.isEmpty) {
                            return _EmptyNotifications();
                          }
                          return ListView.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final n = items[index];
                              return _NotificationTile(
                                notification: n,
                                onTap: () async {
                                  await repository!.markRead(userId, n.id);
                                  if (context.mounted)
                                    Navigator.of(context).pop();
                                  // Navigation by data payload can be added where routes exist.
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  const _NotificationTile({required this.notification, required this.onTap});

  IconData _iconForType(String type) {
    switch (type) {
      case 'group_joined':
        return Icons.group_add_outlined;
      case 'group_target_reached':
        return Icons.flag_outlined;
      case 'order_confirmed':
        return Icons.check_circle_outline;
      case 'order_rejected':
        return Icons.cancel_outlined;
      case 'order_preparing':
        return Icons.inventory_2_outlined;
      case 'order_delivered':
        return Icons.local_shipping_outlined;
      case 'promotion':
        return Icons.local_offer_outlined;
      case 'group_expiring':
        return Icons.timer_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final bg = n.isRead ? Colors.white : const Color(0xFFF1F7F4);
    return Material(
      color: bg,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE6F1EB),
          child: Icon(_iconForType(n.type), color: AppColors.primary),
        ),
        title: Text(
          n.title,
          style: TextStyle(
            fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (n.body.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                n.body,
                style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              _formatTime(n.createdAt),
              style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
            ),
          ],
        ),
        trailing: n.isRead
            ? null
            : const Icon(Icons.circle, size: 10, color: AppColors.primary),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _EmptyNotifications extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFE6F1EB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none,
                color: AppColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.youAreAllCaughtUp,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noNotificationsDescription,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
