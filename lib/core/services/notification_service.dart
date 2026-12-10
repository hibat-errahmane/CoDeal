import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Runs when a push arrives while the app is terminated or in the background.
/// Must stay a top-level function and keep the vm:entry-point annotation.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] background message ${message.messageId}');
  debugPrint(
    '[FCM] title=${message.notification?.title} '
    'body=${message.notification?.body}',
  );
}

/// Minimal Firebase Cloud Messaging integration for Sprint 1:
/// - asks for permission,
/// - stores the device token on the user document,
/// - shows foreground pushes as a snackbar,
/// - handles background and notification-open events.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  bool _initialized = false;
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

    await messaging.requestPermission(alert: true, badge: true, sound: true);
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _showSnackBar('Notification opened: ${_titleOf(message)}');
    });

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _showSnackBar('Opened from notification: ${_titleOf(initialMessage)}');
    }

    // `getToken`/`onTokenRefresh` are deprecated in firebase_messaging 17 in
    // favour of the new registration API, but they are still the supported way
    // to obtain an FCM registration token for console test sends.
    // ignore: deprecated_member_use
    _tokenSubscription = messaging.onTokenRefresh.listen(_saveToken);

    // Register the token for the signed-in user, including on cold start.
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) return;
      unawaited(registerForUser(user.uid));
    });

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      await registerForUser(currentUser.uid);
    }
  }

  Future<void> registerForUser(String uid) async {
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await _saveToken(token, uid: uid);
    } catch (error) {
      debugPrint('[FCM] could not register token: $error');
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

  void _showSnackBar(String message) {
    final messenger = messengerKey.currentState;
    if (messenger == null) {
      debugPrint('[FCM] $message');
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _authSubscription?.cancel();
  }
}
