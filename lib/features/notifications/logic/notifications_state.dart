import 'package:equatable/equatable.dart';

import 'package:codeal/features/notifications/data/models/app_notification.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  /// Newest first.
  final List<AppNotification> items;
  final bool isLoading;
  final String? error;

  int get unreadCount => items.where((item) => !item.read).length;

  NotificationsState copyWith({
    List<AppNotification>? items,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, error];
}
