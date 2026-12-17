import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/sprint5_safety/data/services/fcm_service.dart';

void main() {
  test('FCM payload types map to valid GoRouter fallback paths', () {
    final service = FcmService();

    expect(
      service.parse(RemoteMessage(data: const {'type': 'booking_update'})).path,
      '/treks',
    );
    expect(
      service.parse(RemoteMessage(data: const {
        'type': 'booking_update',
        'trekId': 'abc',
      })).path,
      '/treks/abc',
    );
    expect(
      service.parse(RemoteMessage(data: const {'type': 'safety_alert'})).path,
      '/offline-safety',
    );
    expect(
      service.parse(RemoteMessage(data: const {'type': 'sos_alert'})).path,
      '/offline-safety',
    );
    expect(
      service.parse(RemoteMessage(data: const {})).path,
      '/treks',
    );
  });
}
