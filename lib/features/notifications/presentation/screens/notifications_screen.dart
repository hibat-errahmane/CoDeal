import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/core/router/app_router.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/admin/presentation/screens/admin_sellers_screen.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_group_detail_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/logic/notifications_cubit.dart';
import 'package:codeal/features/notifications/logic/notifications_state.dart';
import 'package:codeal/features/seller/presentation/screens/seller_groups_screen.dart';
import 'package:codeal/l10n/l10n.dart';

/// The notification center: list, unread markers, "mark all as read" and
/// tap to open the related group, promotion or account page.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          l10n.notifications,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            buildWhen: (a, b) => a.unreadCount != b.unreadCount,
            builder: (context, state) => TextButton(
              onPressed: state.unreadCount == 0
                  ? null
                  : () => context.read<NotificationsCubit>().markAllAsRead(),
              child: Text(l10n.notificationsMarkAllRead),
            ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state.isLoading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.items.isEmpty) {
            return _Message(text: l10n.notificationsLoadError);
          }
          if (state.items.isEmpty) {
            return _Message(text: l10n.noNewNotifications);
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                NotificationTile(notification: state.items[index]),
          );
        },
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unread = !notification.read;

    return Material(
      color: unread ? const Color(0xFFE8F2EB) : Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(_iconFor(notification.type), color: AppColors.primary),
        ),
        title: Text(
          notification.title(l10n),
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(notification.message(l10n)),
            const SizedBox(height: 4),
            Text(
              formatNotificationDate(context, notification.createdAt),
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
        trailing: unread
            ? const Icon(Icons.circle, size: 10, color: AppColors.primary)
            : null,
        isThreeLine: true,
        onTap: () {
          context.read<NotificationsCubit>().markAsRead(notification);
          openNotificationTarget(context, notification);
        },
      ),
    );
  }

  static IconData _iconFor(NotificationType type) => switch (type) {
    NotificationType.groupCreated ||
    NotificationType.memberJoined => Icons.group_add_outlined,
    NotificationType.targetReached => Icons.flag_outlined,
    NotificationType.sellerConfirmed ||
    NotificationType.orderConfirmed => Icons.check_circle_outline,
    NotificationType.preparing => Icons.inventory_2_outlined,
    NotificationType.delivered ||
    NotificationType.completed => Icons.local_shipping_outlined,
    NotificationType.sellerRejected ||
    NotificationType.groupCancelled ||
    NotificationType.groupExpired => Icons.cancel_outlined,
    NotificationType.promotionHidden ||
    NotificationType.promotionRestored => Icons.campaign_outlined,
    NotificationType.accountSuspended ||
    NotificationType.accountReactivated => Icons.manage_accounts_outlined,
    NotificationType.verificationSubmitted => Icons.verified_outlined,
    NotificationType.unknown => Icons.notifications_none,
  };
}

String formatNotificationDate(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final material = MaterialLocalizations.of(context);
  return '${material.formatMediumDate(local)} · '
      '${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}

/// Opens the page related to [notification]. Used by the list and by taps
/// on phone notifications.
Future<void> openNotificationTarget(
  BuildContext context,
  AppNotification notification,
) async {
  final authState = context.read<AuthCubit>().state;
  if (authState is! AuthSuccess) return;
  final user = authState.user;
  final navigator = Navigator.of(context);
  final isAdmin = user.role.toLowerCase() == 'admin';

  switch (notification.target) {
    case NotificationTarget.group:
      if (isAdmin) return;
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => NotificationGroupRoute(
            user: user,
            groupId: notification.groupId!,
          ),
        ),
      );
    case NotificationTarget.sellerPromotions:
      if (user.isSeller) {
        await navigator.pushNamed(AppRoutes.sellerWorkspace, arguments: 1);
      }
    case NotificationTarget.sellerAccount:
      // Buyers have no separate account page; the list already shows the
      // message.
      if (user.isSeller) {
        await navigator.pushNamed(AppRoutes.sellerWorkspace, arguments: 4);
      }
    case NotificationTarget.adminSellers:
      if (isAdmin) {
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                title: Text(context.l10n.adminSellerManagementTitle),
              ),
              body: const AdminSellersScreen(),
            ),
          ),
        );
      }
    case NotificationTarget.none:
      break;
  }
}

/// Opens one group with the same repositories the group tabs use.
///
/// The group list is placed under the group details, so "back" first goes
/// to the list, then out of this page.
class NotificationGroupRoute extends StatelessWidget {
  const NotificationGroupRoute({
    super.key,
    required this.user,
    required this.groupId,
  });

  final UserModel user;
  final String groupId;

  @override
  Widget build(BuildContext context) {
    return BuyingGroupsRepositoryScope(
      user: user,
      child: Navigator(
        onGenerateInitialRoutes: (navigator, initialRoute) => [
          MaterialPageRoute<void>(
            builder: (_) => user.isSeller
                ? const SellerGroupsScreen()
                : const BuyingGroupsScreen(showBackButton: true),
          ),
          MaterialPageRoute<void>(
            builder: (_) => BuyingGroupDetailScreen(
              groupId: groupId,
              isSellerView: user.isSeller,
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textGrey),
        ),
      ),
    );
  }
}
