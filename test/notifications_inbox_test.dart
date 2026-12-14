import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/notifications/data/app_notification.dart';
import 'package:codeal/features/notifications/data/notification_repository.dart';
import 'package:codeal/features/notifications/presentation/notification_bell.dart';
import 'package:codeal/l10n/l10n.dart';

class FakeNotificationStore implements NotificationStore {
  final _controller = StreamController<List<AppNotification>>.broadcast();
  List<AppNotification> items;
  final List<String> markedRead = [];
  int markAllReadCalls = 0;

  FakeNotificationStore(this.items) {
    _controller.onListen = () => _controller.add(List.unmodifiable(items));
  }

  void emit(List<AppNotification> next) {
    items = next;
    _controller.add(List.unmodifiable(items));
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) async* {
    yield List.unmodifiable(items);
    yield* _controller.stream;
  }

  @override
  Future<void> markRead(String uid, String notificationId) async {
    markedRead.add(notificationId);
    items = items
        .map(
          (n) => n.id == notificationId
              ? AppNotification(
                  id: n.id,
                  title: n.title,
                  body: n.body,
                  type: n.type,
                  isRead: true,
                  createdAt: n.createdAt,
                  data: n.data,
                )
              : n,
        )
        .toList();
    _controller.add(List.unmodifiable(items));
  }

  @override
  Future<void> markAllRead(String uid) async {
    markAllReadCalls++;
    items = items
        .map(
          (n) => AppNotification(
            id: n.id,
            title: n.title,
            body: n.body,
            type: n.type,
            isRead: true,
            createdAt: n.createdAt,
            data: n.data,
          ),
        )
        .toList();
    _controller.add(List.unmodifiable(items));
  }

  void dispose() {
    _controller.close();
  }
}

Widget _app({required Locale locale, required Widget home}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
}

AppNotification _n(
  String id, {
  bool read = false,
  String title = 'Title',
  String body = 'Body',
  String type = 'general',
}) {
  return AppNotification(
    id: id,
    title: title,
    body: body,
    type: type,
    isRead: read,
    createdAt: DateTime(2026, 1, 1, 10),
  );
}

void main() {
  testWidgets('notification bell shows unread badge count', (tester) async {
    final store = FakeNotificationStore([
      _n('1', read: false),
      _n('2', read: true),
      _n('3', read: false),
    ]);
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: Scaffold(
          body: NotificationBell(userId: 'u1', repository: store),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('clicking bell opens popup and shows empty state', (
    tester,
  ) async {
    final store = FakeNotificationStore(const []);
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: Scaffold(
          body: NotificationBell(userId: 'u1', repository: store),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    expect(find.text(en.notifications), findsOneWidget);
    expect(find.text(en.youAreAllCaughtUp), findsOneWidget);
    expect(find.text(en.noNotificationsDescription), findsOneWidget);
  });

  testWidgets('real notifications are displayed and mark as read works', (
    tester,
  ) async {
    final store = FakeNotificationStore([
      _n(
        '1',
        read: false,
        title: 'Order confirmed',
        body: 'Seller confirmed your order',
        type: 'order_confirmed',
      ),
    ]);
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: Scaffold(
          body: NotificationBell(userId: 'u1', repository: store),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Order confirmed'), findsOneWidget);
    expect(find.text('Seller confirmed your order'), findsOneWidget);

    await tester.tap(find.text('Order confirmed'));
    await tester.pumpAndSettle();

    expect(store.markedRead, contains('1'));
  });

  testWidgets('mark all as read calls repository', (tester) async {
    final store = FakeNotificationStore([
      _n('1', read: false, title: 'A'),
      _n('2', read: false, title: 'B'),
    ]);
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: Scaffold(
          body: NotificationBell(userId: 'u1', repository: store),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.markAllAsRead));
    await tester.pump();

    expect(store.markAllReadCalls, 1);
  });

  testWidgets('notification list updates when a new notification arrives', (
    tester,
  ) async {
    final store = FakeNotificationStore(const []);
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: Scaffold(
          body: NotificationBell(userId: 'u1', repository: store),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();
    expect(find.text('New group member'), findsNothing);

    store.emit([
      _n(
        '1',
        title: 'New group member',
        body: 'Someone joined your group',
        type: 'group_joined',
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('New group member'), findsOneWidget);
  });

  testWidgets(
    'notifications popup supports Arabic RTL and localized empty state',
    (tester) async {
      final store = FakeNotificationStore(const []);
      final ar = lookupAppLocalizations(const Locale('ar'));
      await tester.pumpWidget(
        _app(
          locale: const Locale('ar'),
          home: Scaffold(
            body: NotificationBell(userId: 'u1', repository: store),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();

      expect(find.text(ar.notifications), findsOneWidget);
      expect(find.text(ar.markAllAsRead), findsOneWidget);
      expect(find.text(ar.youAreAllCaughtUp), findsOneWidget);
      expect(find.text(ar.noNotificationsDescription), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text(ar.youAreAllCaughtUp))),
        TextDirection.rtl,
      );
    },
  );
}
