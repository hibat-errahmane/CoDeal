import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Already initialized in this isolate.
  }
  debugPrint('[FCM][bg] messageId=${message.messageId}');
  debugPrint('[FCM][bg] from=${message.from}');
  debugPrint(
    '[FCM][bg] title=${message.notification?.title} '
    'body=${message.notification?.body} data=${message.data}',
  );
}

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

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('[FCM] permission=${settings.authorizationStatus}');

    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    try {
      final currentToken = await messaging.getToken();
      debugPrint('[FCM] current token at init: $currentToken');
    } catch (e) {
      debugPrint('[FCM] failed to get token at init: $e');
    }

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint(
        '[FCM][fg] messageId=${message.messageId} from=${message.from}',
      );
      debugPrint(
        '[FCM][fg] title=${message.notification?.title} body=${message.notification?.body} data=${message.data}',
      );
      _showForegroundMessage(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint(
        '[FCM][open] messageId=${message.messageId} data=${message.data}',
      );
      unawaited(_persistIncomingMessage(message));
      _showSnackBar('Notification opened: ${_titleOf(message)}');
    });

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        '[FCM][initial] messageId=${initialMessage.messageId} data=${initialMessage.data}',
      );
      unawaited(_persistIncomingMessage(initialMessage));
      _showSnackBar('Opened from notification: ${_titleOf(initialMessage)}');
    } else {
      debugPrint('[FCM] no initial message');
    }

    _tokenSubscription = messaging.onTokenRefresh.listen((token) {
      debugPrint('[FCM] token refreshed: $token');
      unawaited(_saveToken(token));
    });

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
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint('[FCM] current token for $uid: $token');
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
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'fcmToken': token, // latest token for easy test-message targeting
        'fcmTokens': FieldValue.arrayUnion([token]), // legacy/history
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('[FCM] token saved for $userId: $token');
    } catch (error) {
      debugPrint('[FCM] failed to save token: $error');
    }
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title = _titleOf(message);
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    unawaited(_persistIncomingMessage(message));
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

  Future<void> _persistIncomingMessage(RemoteMessage message) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final title = _titleOf(message);
      final body =
          message.notification?.body ?? message.data['body']?.toString() ?? '';
      final type = message.data['type']?.toString() ?? 'general';
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .add({
            'title': title,
            'body': body,
            'type': type,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
            'data': message.data,
            'messageId': message.messageId,
          });
      debugPrint(
        '[FCM] persisted notification for $uid (${message.messageId})',
      );
    } catch (e) {
      debugPrint('[FCM] failed to persist notification: $e');
    }
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _authSubscription?.cancel();
  }
}
