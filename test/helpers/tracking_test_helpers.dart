import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/tracking/data/in_memory_tracking_repository.dart';
import 'package:khojmarga/features/tracking/data/location_tracking_service.dart';
import 'package:khojmarga/features/tracking/domain/track_point.dart';
import 'package:khojmarga/features/tracking/domain/track_session.dart';
import 'package:khojmarga/features/tracking/domain/tracking_metrics.dart';
import 'package:khojmarga/features/tracking/domain/tracking_repository.dart';

/// Test double for the GPS service. No platform channels are touched; the
/// test decides which [TrackPoint]s arrive and when, via [emit].
class FakeLocationTrackingService extends LocationTrackingService {
  final StreamController<TrackPoint> controller =
      StreamController<TrackPoint>.broadcast();

  /// When set, [startTracking] throws it (permission denied, GPS off, ...).
  Object? startError;

  int startCalls = 0;
  bool _tracking = false;
  bool _paused = false;

  @override
  bool get isTracking => _tracking;

  @override
  bool get isPaused => _paused;

  @override
  Stream<TrackPoint> get trackPoints => controller.stream;

  @override
  Future<void> validateReadiness({bool requestPermission = true}) async {}

  @override
  Future<Stream<TrackPoint>> startTracking() async {
    startCalls++;
    final error = startError;
    if (error != null) throw error;
    _tracking = true;
    _paused = false;
    return controller.stream;
  }

  @override
  Future<void> pauseTracking() async {
    _paused = true;
  }

  @override
  Future<void> resumeTracking() async {
    _paused = false;
  }

  @override
  Future<void> stopTracking() async {
    _tracking = false;
    _paused = false;
  }

  @override
  Future<void> dispose() async {
    await stopTracking();
    if (!controller.isClosed) await controller.close();
  }

  void emit(TrackPoint point) => controller.add(point);
}

/// A point on a north-bound walk along the 84°E meridian. Each step is
/// 0.001° of latitude (~111 m), one minute and 10 m of climb apart, so three
/// points (i = 0..2) give exactly: 222 m, +20 m, 2:00, 6.7 km/h, 9:00 /km.
TrackPoint walkPoint(int i) => TrackPoint(
  latitude: 28.0 + 0.001 * i,
  longitude: 84.0,
  elevationMeters: 3000.0 + 10 * i,
  timestamp: DateTime.utc(2025, 1, 15, 6).add(Duration(minutes: i)),
);

/// A point ~980 m from the 84°E meridian trail (well past the 50 m limit).
TrackPoint farOffTrailPoint(int minute) => TrackPoint(
  latitude: 28.002,
  longitude: 84.01,
  elevationMeters: 3020,
  timestamp: DateTime.utc(2025, 1, 15, 6).add(Duration(minutes: minute)),
);

/// A 3 km trail along the 84°E meridian, for ETA / off-route tests.
List<TrackPoint> meridianTrail() => [
  for (var i = 0; i <= 30; i++)
    TrackPoint(
      latitude: 28.0 + 0.001 * i,
      longitude: 84.0,
      timestamp: DateTime.utc(2025, 1, 15, 6),
    ),
];

TrackSession makeSession({
  required String id,
  String name = 'Annapurna day hike',
  String userId = 'guest',
  DateTime? startedAt,
  double distanceMeters = 5000,
  Duration elapsed = const Duration(hours: 2, minutes: 5),
  double gain = 800,
  double loss = 300,
  List<TrackPoint>? points,
  String gpxData = '',
}) {
  final start = startedAt ?? DateTime(2026, 12, 15, 6);
  return TrackSession(
    id: id,
    userId: userId,
    name: name,
    startedAt: start,
    endedAt: start.add(elapsed),
    metrics: TrackingMetrics(
      distanceMeters: distanceMeters,
      elevationGainMeters: gain,
      elevationLossMeters: loss,
      elapsedDuration: elapsed,
      movingDuration: elapsed - const Duration(minutes: 10),
      currentSpeedMps: 1.2,
      averageSpeedMps: distanceMeters / elapsed.inSeconds,
    ),
    points: points ?? [walkPoint(0), walkPoint(1), walkPoint(2)],
    gpxData: gpxData,
  );
}

/// In-memory repository that can be told to fail, or to hold a load open.
class ControllableTrackingRepository implements TrackingRepository {
  final InMemoryTrackingRepository inner = InMemoryTrackingRepository();
  bool failLoad = false;
  bool failDelete = false;
  Completer<void>? loadGate;

  @override
  Future<void> saveTrackSession(TrackSession session) =>
      inner.saveTrackSession(session);

  @override
  Future<List<TrackSession>> getUserTrackHistory(String userId) async {
    final gate = loadGate;
    if (gate != null) await gate.future;
    if (failLoad) throw StateError('boom');
    return inner.getUserTrackHistory(userId);
  }

  @override
  Future<TrackSession?> getTrackSessionById(String id) =>
      inner.getTrackSessionById(id);

  @override
  Future<void> deleteTrackSession(String id) async {
    if (failDelete) throw StateError('cannot delete');
    await inner.deleteTrackSession(id);
  }
}

/// Captures platform-channel calls so tests can assert on haptics and the
/// clipboard without a real device.
class PlatformChannelRecorder {
  final List<MethodCall> calls = [];
  String? clipboardText;

  int get hapticCount =>
      calls.where((call) => call.method == 'HapticFeedback.vibrate').length;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          calls.add(call);
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<dynamic, dynamic>;
            clipboardText = args['text'] as String?;
          }
          return null;
        });
  }

  void uninstall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  }
}

/// Gives the test a tall surface so long scrolling screens are fully laid out.
void useTallScreen(WidgetTester tester, {double height = 2400}) {
  tester.view.physicalSize = Size(800, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
