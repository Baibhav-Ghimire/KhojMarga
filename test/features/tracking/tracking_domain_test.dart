import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/tracking/data/gpx_serializer.dart';
import 'package:khojmarga/features/tracking/data/in_memory_tracking_repository.dart';
import 'package:khojmarga/features/tracking/domain/off_route_detector.dart';
import 'package:khojmarga/features/tracking/domain/pace_eta_predictor.dart';
import 'package:khojmarga/features/tracking/domain/track_metrics_calculator.dart';
import 'package:khojmarga/features/tracking/domain/track_point.dart';
import 'package:khojmarga/features/tracking/domain/track_session.dart';
import 'package:khojmarga/features/tracking/domain/tracking_metrics.dart';

void main() {
  final start = DateTime.utc(2026, 1, 1);

  TrackPoint point({
    required double latitude,
    required double longitude,
    required int seconds,
    double? elevationMeters,
  }) {
    return TrackPoint(
      latitude: latitude,
      longitude: longitude,
      timestamp: start.add(Duration(seconds: seconds)),
      elevationMeters: elevationMeters,
    );
  }

  group('TrackMetricsCalculator', () {
    test('calculates distance, speed, and elevation with a deadband', () {
      final calculator = TrackMetricsCalculator();
      final metrics = calculator.calculate([
        point(latitude: 27, longitude: 85, seconds: 0, elevationMeters: 100),
        point(
          latitude: 27,
          longitude: 85.001,
          seconds: 60,
          elevationMeters: 101,
        ),
        point(
          latitude: 27,
          longitude: 85.002,
          seconds: 120,
          elevationMeters: 110,
        ),
      ]);

      expect(metrics.distanceMeters, greaterThan(190));
      expect(metrics.distanceMeters, lessThan(210));
      expect(metrics.elapsedDuration, const Duration(minutes: 2));
      expect(metrics.elevationGainMeters, 10);
      expect(metrics.elevationLossMeters, 0);
      expect(metrics.movingDuration, const Duration(minutes: 2));
    });
  });

  group('PaceEtaPredictor', () {
    test('predicts a deterministic flat-route ETA', () {
      final result = const PaceEtaPredictor().predict(
        remainingDistanceMeters: 5000,
        elevationGainMeters: 0,
        elevationLossMeters: 0,
        from: start,
      );

      expect(result.estimatedDuration, const Duration(hours: 1));
      expect(result.eta, start.add(const Duration(hours: 1)));
    });
  });

  group('OffRouteDetector', () {
    test('measures distance from the route and handles missing geometry', () {
      final detector = OffRouteDetector(thresholdMeters: 50);
      final route = [
        point(latitude: 27, longitude: 85, seconds: 0),
        point(latitude: 27, longitude: 85.01, seconds: 60),
      ];

      expect(
        detector.isOffRoute(
          point: point(latitude: 27, longitude: 85.005, seconds: 30),
          polyline: route,
        ),
        isFalse,
      );
      expect(
        detector.distanceToPolylineMeters(
          point: point(latitude: 27, longitude: 85, seconds: 30),
          polyline: const [],
        ),
        isNull,
      );
    });
  });

  group('GPX and track history', () {
    test(
      'round-trips point data and stores user history newest first',
      () async {
        const serializer = GpxSerializer();
        final points = [
          point(latitude: 27, longitude: 85, seconds: 0, elevationMeters: 100),
          point(
            latitude: 27.001,
            longitude: 85.002,
            seconds: 60,
            elevationMeters: 110,
          ),
        ];
        final session = TrackSession(
          id: 'session-1',
          userId: 'user-1',
          name: 'Ridge & valley',
          startedAt: start,
          endedAt: start.add(const Duration(minutes: 1)),
          metrics: TrackingMetrics.zero,
          points: points,
        );
        final decoded = serializer.fromGpx(serializer.toGpx(session));

        expect(decoded, hasLength(points.length));
        expect(decoded.last.latitude, points.last.latitude);
        expect(decoded.last.elevationMeters, points.last.elevationMeters);
        expect(decoded.last.timestamp, points.last.timestamp);

        final repository = InMemoryTrackingRepository();
        await repository.saveTrackSession(session);
        final newerSession = TrackSession(
          id: 'session-2',
          userId: 'user-1',
          name: 'Second route',
          startedAt: start.add(const Duration(days: 1)),
          metrics: TrackingMetrics.zero,
          points: points,
        );
        await repository.saveTrackSession(newerSession);
        await repository.saveTrackSession(
          TrackSession(
            id: 'other-user-session',
            userId: 'user-2',
            name: 'Private route',
            startedAt: start,
            metrics: TrackingMetrics.zero,
            points: points,
          ),
        );

        final history = await repository.getUserTrackHistory('user-1');
        expect(history.map((item) => item.id), ['session-2', 'session-1']);
        expect(await repository.getTrackSessionById('session-1'), session);

        await repository.deleteTrackSession('session-1');
        expect(await repository.getTrackSessionById('session-1'), isNull);
      },
    );
  });
}
