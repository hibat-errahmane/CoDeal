import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/logic/notifications_cubit.dart';
import 'package:codeal/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:codeal/l10n/l10n.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] background message ${message.messageId}');
  debugPrint(
    '[FCM] title=${message.notification?.title} '
    'body=${message.notification?.body}',
  );
}

/// Device-side notification handling.
///
/// * FCM: asks for permission, saves this phone's token in
///   `users/{uid}.fcmTokens`, follows token refresh, and removes the token
///   on sign-out. (On the free Spark plan nothing sends automatic pushes;
///   you can still send manual messages from Firebase Console.)
/// * In-app notifications: when a new Firestore notification arrives while
///   the app is running, shows a snackbar (app open) or a phone
///   notification (app in background).
/// * Taps: opens the related group, promotion or account page.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Lets a tapped notification open a screen from outside the widget tree.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'codeal_activity',
        'CoDeal activity',
        channelDescription: 'Group, promotion and account updates',
        importance: Importance.high,
        priority: Priority.high,
      );

  bool _initialized = false;
  bool _localNotificationsReady = false;
  AppNotification? _pendingTap;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<User?>? _authSubscription;

  bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_initialized || !_isSupported) return;
    _initialized = true;

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final messaging = FirebaseMessaging.instance;

    // On Android 13+ this also asks for the POST_NOTIFICATIONS permission.
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await _initLocalNotifications();

    FirebaseMessaging.onMessage.listen(_showForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleOpenedMessage(initialMessage);
    }

    _tokenSubscription = messaging.onTokenRefresh.listen(_saveToken);

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) return;
      unawaited(registerForUser(user.uid));
    });

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      await registerForUser(currentUser.uid);
    }
  }

  Future<void> _initLocalNotifications() async {
    try {
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // Permission is already requested through FCM above.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _openFromPayload(response.payload),
      );
      _localNotificationsReady = true;

      // The app was started by tapping one of our phone notifications.
      final launch = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        _openFromPayload(launch!.notificationResponse?.payload);
      }
    } catch (error) {
      debugPrint('[Notifications] local notifications unavailable: $error');
    }
  }

  Future<void> registerForUser(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await _saveToken(token, uid: uid);
    } catch (error) {
      debugPrint('[FCM] could not register token: $error');
    }
  }

  /// Removes this phone's token from the signed-in user's document.
  /// Call it BEFORE signing out, while the user is still authenticated, so
  /// the next person who signs in on this phone does not get their pushes.
  Future<void> unregisterCurrentUser() async {
    if (!_isSupported) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final token = await FirebaseMessaging.instance.getToken().timeout(
        const Duration(seconds: 5),
      );
      if (token == null) return;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
            'fcmTokens': FieldValue.arrayRemove([token]),
          })
          .timeout(const Duration(seconds: 5));
      debugPrint('[FCM] token removed for $uid');
    } catch (error) {
      debugPrint('[FCM] could not remove token: $error');
    }
  }

  Future<void> _saveToken(String token, {String? uid}) async {
    final userId = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('[FCM] token saved for $userId: $token');
    } catch (error) {
      debugPrint('[FCM] failed to save token: $error');
    }
  }

  /// Called by [NotificationsCubit] when a new notification arrives while
  /// the app is running.
  void showArrival(AppNotification notification) {
    final context = navigatorKey.currentContext;
    final l10n = context != null
        ? context.l10n
        : lookupAppLocalizations(const Locale('en'));
    final title = notification.title(l10n);
    final body = notification.message(l10n);

    final isForeground =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

    if (isForeground || !_localNotificationsReady) {
      _showSnackBar(
        '$title\n$body',
        actionLabel: l10n.notificationView,
        onAction: () => _open(notification),
      );
      return;
    }

    unawaited(
      _localNotifications
          .show(
            id: notification.id.hashCode & 0x7fffffff,
            title: title,
            body: body,
            notificationDetails: const NotificationDetails(
              android: _androidDetails,
              iOS: DarwinNotificationDetails(),
            ),
            payload: jsonEncode(notification.toPayload()),
          )
          .catchError((Object error) {
            debugPrint('[Notifications] could not show: $error');
          }),
    );
  }

  /// Opens a notification that was tapped before the user's home screen was
  /// ready (for example when the tap started the app).
  void openPendingTap() {
    final pending = _pendingTap;
    if (pending == null) return;
    _pendingTap = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _open(pending));
  }

  void _openFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final data = jsonDecode(payload);
      if (data is Map<String, dynamic>) {
        _open(AppNotification.fromPayload(data));
      }
    } catch (error) {
      debugPrint('[Notifications] bad payload: $error');
    }
  }

  void _open(AppNotification notification) {
    final context = navigatorKey.currentContext;
    if (context == null || context.read<AuthCubit>().state is! AuthSuccess) {
      _pendingTap = notification;
      return;
    }
    if (notification.id.isNotEmpty) {
      unawaited(context.read<NotificationsCubit>().markAsRead(notification));
    }
    unawaited(openNotificationTarget(context, notification));
  }

  void _handleOpenedMessage(RemoteMessage message) {
    // Messages sent manually from Firebase Console may carry the same data
    // keys as our notifications (type, groupId, promotionId).
    if (message.data['type'] != null) {
      _open(AppNotification.fromPayload(message.data));
      return;
    }
    _showSnackBar('Notification opened: ${_titleOf(message)}');
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title = _titleOf(message);
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    _showSnackBar(body.isEmpty ? title : '$title\n$body');
  }

  String _titleOf(RemoteMessage message) {
    return message.notification?.title ??
        message.data['title']?.toString() ??
        'New notification';
  }

  void _showSnackBar(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null) {
      debugPrint('[FCM] $message');
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(label: actionLabel, onPressed: onAction)
              : null,
        ),
      );
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _authSubscription?.cancel();
  }
}
