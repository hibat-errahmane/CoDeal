import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/features/notifications/logic/notifications_state.dart';

/// Keeps the signed-in user's notification list and unread count up to
/// date with a live Firestore listener.
///
/// Admins see `admin_notifications`; buyers and sellers see their own
/// `users/{uid}/notifications`.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(
    this._repository, {
    this.onArrival,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const NotificationsState());

  final NotificationRepository _repository;

  /// Called once for each new unread notification that arrives while the
  /// app is running (used to show a phone notification or a snackbar).
  final void Function(AppNotification notification)? onArrival;

  final DateTime Function() _clock;

  /// Only notifications created this recently are treated as "new arrivals".
  /// Older unread ones are just listed, not popped up again.
  static const arrivalWindow = Duration(minutes: 5);

  StreamSubscription<List<AppNotification>>? _subscription;
  String? _userId;
  final Set<String> _knownIds = {};
  bool _hasFirstSnapshot = false;

  String? get userId => _userId;

  void start(UserModel user) {
    if (_userId == user.uid) return;
    stop();
    _userId = user.uid;
    emit(const NotificationsState(isLoading: true));

    final isAdmin = user.role.toLowerCase() == 'admin';
    final stream = isAdmin
        ? _repository.watchAdminNotifications(user.uid)
        : _repository.watchUserNotifications(user.uid);

    _subscription = stream.listen(
      _onNotifications,
      onError: (Object error) {
        debugPrint('[Notifications] listener error: $error');
        if (!isClosed) {
          emit(state.copyWith(isLoading: false, error: error.toString()));
        }
      },
    );
  }

  void stop() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _userId = null;
    _knownIds.clear();
    _hasFirstSnapshot = false;
    if (!isClosed) emit(const NotificationsState());
  }

  void _onNotifications(List<AppNotification> items) {
    if (isClosed) return;
    final callback = onArrival;
    if (_hasFirstSnapshot && callback != null) {
      final now = _clock();
      for (final item in items) {
        final createdAt = item.createdAt;
        final isRecent =
            createdAt == null || now.difference(createdAt) < arrivalWindow;
        if (!item.read && isRecent && !_knownIds.contains(item.id)) {
          callback(item);
        }
      }
    }
    _hasFirstSnapshot = true;
    _knownIds.addAll(items.map((item) => item.id));
    emit(NotificationsState(items: items));
  }

  Future<void> markAsRead(AppNotification notification) async {
    final uid = _userId;
    if (uid == null) return;
    final current = state.items
        .where((item) => item.id == notification.id)
        .firstOrNull;
    if (current != null && current.read) return;

    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            item.id == notification.id ? item.copyWith(read: true) : item,
        ],
      ),
    );
    try {
      await _repository.markAsRead(uid, current ?? notification);
    } catch (error) {
      debugPrint('[Notifications] could not mark as read: $error');
    }
  }

  Future<void> markAllAsRead() async {
    final uid = _userId;
    if (uid == null) return;
    final before = state.items;
    emit(
      state.copyWith(
        items: [for (final item in before) item.copyWith(read: true)],
      ),
    );
    try {
      await _repository.markAllAsRead(uid, before);
    } catch (error) {
      debugPrint('[Notifications] could not mark all as read: $error');
    }
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
