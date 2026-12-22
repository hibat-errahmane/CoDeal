import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:codeal/core/services/push_outbox.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/auth/logic/auth_state.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/logic/notifications_cubit.dart';
import 'package:codeal/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:codeal/l10n/l10n.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Only the id: titles and texts contain group and store names, and
  // debugPrint also writes to the device log in release builds.
  debugPrint('[FCM] background message ${message.messageId}');
}

/// Short form of an FCM token for logs. A full token lets anyone who reads
/// the device log add this phone to their own account.
@visibleForTesting
String redactToken(String token) =>
    token.length <= 6 ? '***' : '***${token.substring(token.length - 6)}';

/// Makes sure this phone's FCM token is registered to one account only.
///
/// If the token was last saved for another account (or nobody knows, for
/// example after an app update), the old token is deleted at FCM before a
/// new one is taken. Pushes still addressed to the old token then fail as
/// "unregistered", and the push backend removes it from the previous
/// account. Without this, a token left on account A after an offline
/// sign-out would show A's pushes to the next person who signs in.
class PushTokenOwnership {
  PushTokenOwnership({
    required this._deleteToken,
    required this._getToken,
    Future<SharedPreferences> Function()? preferences,
  }) : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String storageKey = 'codeal_fcm_token_owner_v1';

  final Future<void> Function() _deleteToken;
  final Future<String?> Function() _getToken;
  final Future<SharedPreferences> Function() _preferences;

  /// Returns the token to save for [uid]. Throws if the old token could not
  /// be deleted: then nothing may be saved for [uid] yet (try again later).
  Future<String?> tokenFor(String uid) async {
    final prefs = await _preferences();
    if (prefs.getString(storageKey) != uid) {
      await _deleteToken();
    }
    return _getToken();
  }

  /// Call after the token was saved in `users/{uid}.fcmTokens`.
  Future<void> markSavedFor(String uid) async {
    final prefs = await _preferences();
    await prefs.setString(storageKey, uid);
  }
}

/// Device-side notification handling.
///
/// * FCM: asks for permission, saves this phone's token in
///   `users/{uid}.fcmTokens` (plus the app language in `pushLocale`),
///   follows token refresh, and removes the token on sign-out. Pushes are
///   sent by the CoDeal push backend (`push_backend/`, see [PushOutbox]).
///   Android shows them itself when the app is in the background or closed.
/// * In-app notifications: when a new Firestore notification arrives while
///   the app is running, shows a snackbar (app open) or, only when no push
///   backend is configured, a local phone notification (app in background).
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
  AppLifecycleListener? _lifecycleListener;

  /// Last token saved by this phone, so a refreshed token replaces it.
  String? _currentToken;

  /// Language for pushes ('en' or 'ar'), saved next to the tokens so the
  /// push backend writes the text in the user's language.
  String _pushLocale = 'en';

  final PushTokenOwnership _tokenOwnership = PushTokenOwnership(
    deleteToken: () => FirebaseMessaging.instance.deleteToken(),
    getToken: () => FirebaseMessaging.instance.getToken(),
  );

  /// Registrations run one after another (sign-in and app start can both
  /// ask at the same moment), so a token is never deleted twice in a race.
  Future<void> _registration = Future<void>.value();

  /// Set when a registration could not finish (for example offline); it is
  /// retried when the app returns to the foreground.
  bool _registrationPending = false;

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
      // Sends push requests that could not be sent earlier (offline).
      unawaited(PushOutbox.instance.flush());
    });

    // Wakes the free push server early and retries waiting push requests
    // whenever the app comes back to the foreground.
    PushOutbox.instance.warmUp();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        unawaited(PushOutbox.instance.flush());
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (_registrationPending && uid != null) {
          unawaited(registerForUser(uid));
        }
      },
    );

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      await registerForUser(currentUser.uid);
    }
  }

  /// Saves the app language used for push texts. Called when the user
  /// changes the language (see `main.dart`).
  Future<void> setPushLocale(String languageCode) async {
    final code = languageCode == 'ar' ? 'ar' : 'en';
    if (code == _pushLocale) return;
    _pushLocale = code;
    if (!_isSupported) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'pushLocale': code,
      });
    } catch (error) {
      debugPrint('[FCM] could not save push language: $error');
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

  Future<void> registerForUser(String uid) {
    final next = _registration.then((_) => _register(uid));
    _registration = next;
    return next;
  }

  Future<void> _register(String uid) async {
    // The user may have changed while this waited for an earlier call.
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    try {
      final token = await _tokenOwnership.tokenFor(uid);
      if (token == null) return;
      final saved = await _saveToken(token, uid: uid);
      if (saved) {
        await _tokenOwnership.markSavedFor(uid);
        _registrationPending = false;
      } else {
        _registrationPending = true;
      }
    } catch (error) {
      // Includes a failed deleteToken(): the old account's token must not
      // be saved for this user, so nothing is saved until the next try.
      _registrationPending = true;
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

  /// Returns true when the token was saved.
  Future<bool> _saveToken(String token, {String? uid}) async {
    final userId = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return false;

    try {
      final users = FirebaseFirestore.instance.collection('users');
      await users.doc(userId).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'pushLocale': _pushLocale,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final previous = _currentToken;
      _currentToken = token;
      // A refreshed token replaces the old one, which no longer works.
      if (previous != null && previous != token) {
        await users.doc(userId).update({
          'fcmTokens': FieldValue.arrayRemove([previous]),
        });
      }
      debugPrint('[FCM] token saved for $userId: ${redactToken(token)}');
      return true;
    } catch (error) {
      debugPrint('[FCM] failed to save token: $error');
      return false;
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

    // In the background the FCM push for this record is shown by Android
    // itself, so a local notification would be a second copy.
    if (PushOutbox.instance.isEnabled) return;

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
    // A push for a CoDeal notification record: the in-app listener
    // (NotificationsCubit -> showArrival) already shows that record, so
    // showing the push too would be a duplicate snackbar.
    if (_isCoDealRecord(message)) return;
    final title = _titleOf(message);
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    _showSnackBar(body.isEmpty ? title : '$title\n$body');
  }

  static bool _isCoDealRecord(RemoteMessage message) =>
      message.data['type'] != null &&
      (message.data['id']?.toString().isNotEmpty ?? false);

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
    _lifecycleListener?.dispose();
    PushOutbox.instance.dispose();
  }
}
