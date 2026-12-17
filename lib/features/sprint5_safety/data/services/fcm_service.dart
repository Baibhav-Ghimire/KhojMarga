import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  debugPrint('FCM background message: ${message.messageId}');
}

class FcmNotificationLink {
  const FcmNotificationLink({
    required this.type,
    required this.path,
  });

  final String type;
  final String path;
}

class FcmService {
  FcmService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging,
        _firestore = firestore;

  final FirebaseMessaging? _messaging;
  final FirebaseFirestore? _firestore;

  FirebaseMessaging get _messagingInstance =>
      _messaging ?? FirebaseMessaging.instance;

  Future<bool> requestPermission() async {
    try {
      final settings = await _messagingInstance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }

  Future<String?> getToken() async {
    try {
      return await _messagingInstance.getToken();
    } catch (_) {
      return null;
    }
  }

  Future<void> syncToken(String uid) async {
    final firestore = _firestore ?? FirebaseFirestore.instance;
    final token = await getToken();
    if (token == null || uid.isEmpty) return;
    await firestore.collection('users').doc(uid).set({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<String> onTokenRefresh() => _messagingInstance.onTokenRefresh;

  Future<void> syncRefreshedToken(String uid, String token) async {
    if (uid.isEmpty || token.isEmpty) return;
    final firestore = _firestore ?? FirebaseFirestore.instance;
    await firestore.collection('users').doc(uid).set({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  FcmNotificationLink parse(RemoteMessage message) {
    final data = message.data;
    final type = data['type']?.toString() ?? '';
    switch (type) {
      case 'booking_update':
        final trekId = data['trekId']?.toString();
        return FcmNotificationLink(
          type: type,
          path: trekId == null || trekId.isEmpty ? '/treks' : '/treks/$trekId',
        );
      case 'safety_alert':
        return const FcmNotificationLink(
          type: 'safety_alert',
          path: '/offline-safety',
        );
      case 'sos_alert':
        return const FcmNotificationLink(
          type: 'sos_alert',
          path: '/offline-safety',
        );
      default:
        return const FcmNotificationLink(type: 'unknown', path: '/treks');
    }
  }

  void listen({
    required void Function(RemoteMessage message) onForeground,
    required void Function(RemoteMessage message) onOpened,
  }) {
    FirebaseMessaging.onMessage.listen(onForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(onOpened);
  }

  Future<RemoteMessage?> getInitialMessage() =>
      FirebaseMessaging.instance.getInitialMessage();
}

final fcmServiceProvider = Provider<FcmService>((ref) => FcmService());
