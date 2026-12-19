import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/data/repositories/auth_repo_abstract.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/features/notifications/logic/notifications_cubit.dart';
import 'package:codeal/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:codeal/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:codeal/l10n/app_localizations.dart';

/// In-memory stand-in for Firestore.
class FakeNotificationRepository implements NotificationRepository {
  final controller = StreamController<List<AppNotification>>.broadcast();
  final markedRead = <String>[];
  int markAllCalls = 0;
  String? watchedAdmin;

  @override
  Stream<List<AppNotification>> watchUserNotifications(String uid) =>
      controller.stream;

  @override
  Stream<List<AppNotification>> watchAdminNotifications(String adminId) {
    watchedAdmin = adminId;
    return controller.stream;
  }

  @override
  Future<void> markAsRead(String uid, AppNotification notification) async {
    markedRead.add(notification.id);
  }

  @override
  Future<void> markAllAsRead(
    String uid,
    Iterable<AppNotification> notifications,
  ) async {
    markAllCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAuthRepo implements AbstractAuthRepo {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserModel user(String role) => UserModel(
  uid: 'u1',
  fullName: 'Test',
  email: 't@example.com',
  phoneNumber: '',
  role: role,
  termsAccepted: true,
);

AppNotification item(String id, {bool read = false, DateTime? createdAt}) =>
    AppNotification(
      id: id,
      type: NotificationType.memberJoined,
      actorId: 'buyerB',
      subject: 'Rice friends',
      groupId: 'g1',
      read: read,
      createdAt: createdAt ?? DateTime(2026, 12, 13, 12),
    );

void main() {
  group('NotificationsCubit', () {
    test('counts unread items and only announces new recent ones', () async {
      final repo = FakeNotificationRepository();
      final now = DateTime(2026, 12, 13, 12, 30);
      final arrivals = <String>[];
      final cubit = NotificationsCubit(
        repo,
        onArrival: (n) => arrivals.add(n.id),
        clock: () => now,
      )..start(user('customer'));

      // First snapshot: existing items are listed but not announced.
      repo.controller.add([item('old', createdAt: now)]);
      await pumpEventQueue();
      expect(cubit.state.unreadCount, 1);
      expect(arrivals, isEmpty);

      // A new recent item is announced once.
      final fresh = item(
        'new',
        createdAt: now.subtract(const Duration(seconds: 5)),
      );
      repo.controller.add([fresh, item('old', createdAt: now)]);
      await pumpEventQueue();
      repo.controller.add([fresh, item('old', createdAt: now)]);
      await pumpEventQueue();
      expect(arrivals, ['new']);
      expect(cubit.state.unreadCount, 2);

      // An old unread item appearing later is listed, not announced.
      final stale = item(
        'stale',
        createdAt: now.subtract(const Duration(hours: 2)),
      );
      repo.controller.add([fresh, item('old', createdAt: now), stale]);
      await pumpEventQueue();
      expect(arrivals, ['new']);

      await cubit.markAsRead(fresh);
      expect(repo.markedRead, ['new']);
      expect(cubit.state.unreadCount, 2);

      await cubit.markAllAsRead();
      expect(repo.markAllCalls, 1);
      expect(cubit.state.unreadCount, 0);

      cubit.stop();
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('admins listen to admin notifications', () async {
      final repo = FakeNotificationRepository();
      final cubit = NotificationsCubit(repo)..start(user('admin'));
      expect(repo.watchedAdmin, 'u1');
      await cubit.close();
    });
  });

  group('NotificationBell', () {
    Widget app(NotificationsCubit cubit) => MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(repository: _NoAuthRepo()),
        ),
        BlocProvider<NotificationsCubit>.value(value: cubit),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(appBar: AppBar(actions: const [NotificationBell()])),
      ),
    );

    testWidgets('shows the unread badge and opens the list', (tester) async {
      final repo = FakeNotificationRepository();
      final cubit = NotificationsCubit(repo)..start(user('customer'));
      await tester.pumpWidget(app(cubit));

      repo.controller.add([item('a'), item('b'), item('c', read: true)]);
      await tester.pump();
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byType(NotificationBell));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.text('New member joined'), findsNWidgets(3));
      expect(find.text('A buyer joined "Rice friends".'), findsNWidgets(3));

      // Tapping an item marks it as read. (Signed-out test user, so no
      // navigation happens.)
      await tester.tap(find.text('New member joined').first);
      await tester.pump();
      expect(repo.markedRead, ['a']);

      await tester.tap(find.text('Mark all as read'));
      await tester.pump();
      expect(repo.markAllCalls, 1);
      expect(cubit.state.unreadCount, 0);

      await cubit.close();
    });

    testWidgets('works without a NotificationsCubit (plain bell)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(appBar: AppBar(actions: const [NotificationBell()])),
        ),
      );
      await tester.tap(find.byType(NotificationBell));
      await tester.pump();
      expect(find.text('No new notifications.'), findsOneWidget);
    });
  });
}
