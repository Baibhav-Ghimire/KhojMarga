import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/tracking/presentation/tracking_formatters.dart';

void main() {
  group('TrackingFormatters.distance', () {
    test('shows metres below 1 km', () {
      expect(TrackingFormatters.distance(0), '0 m');
      expect(TrackingFormatters.distance(850), '850 m');
    });

    test('switches to km without ever showing "1000 m"', () {
      expect(TrackingFormatters.distance(999.6), '1.00 km');
      expect(TrackingFormatters.distance(12345), '12.35 km');
    });

    test('treats invalid values as zero', () {
      expect(TrackingFormatters.distance(-5), '0 m');
      expect(TrackingFormatters.distance(double.nan), '0 m');
    });
  });

  group('TrackingFormatters.duration', () {
    test('formats minutes and hours', () {
      expect(TrackingFormatters.duration(const Duration(seconds: 59)), '0:59');
      expect(
        TrackingFormatters.duration(const Duration(seconds: 3723)),
        '1:02:03',
      );
    });

    test('clamps negative durations', () {
      expect(TrackingFormatters.duration(const Duration(seconds: -4)), '0:00');
    });
  });

  group('speed, pace and elevation', () {
    test('converts m/s to km/h', () {
      expect(TrackingFormatters.speed(1.0), '3.6 km/h');
      expect(TrackingFormatters.speed(-1), '0.0 km/h');
    });

    test('pace is "--" when standing still and carries 60 s', () {
      expect(TrackingFormatters.pace(0), '--');
      expect(TrackingFormatters.pace(1.0), '16:40 /km');
      expect(TrackingFormatters.pace(1000 / 59.9), '1:00 /km');
    });

    test('elevation uses thousands separators', () {
      expect(TrackingFormatters.elevation(1240.4), '1,240 m');
      expect(TrackingFormatters.elevation(-3), '0 m');
    });
  });

  group('TrackingFormatters.eta', () {
    final now = DateTime(2026, 12, 14, 10);

    test('same day', () {
      expect(
        TrackingFormatters.eta(DateTime(2026, 12, 14, 15, 5), now: now),
        '3:05 PM',
      );
    });

    test('marks later days', () {
      expect(
        TrackingFormatters.eta(DateTime(2026, 12, 15, 0, 0), now: now),
        '12:00 AM (+1d)',
      );
      expect(
        TrackingFormatters.eta(DateTime(2026, 12, 16, 12, 30), now: now),
        '12:30 PM (+2d)',
      );
    });
  });

  group('TrackingFormatters.elevationChange', () {
    test('sums ascent and descent and ignores GPS jitter', () {
      final result = TrackingFormatters.elevationChange([
        100,
        100.4,
        110,
        105,
        105.5,
        130,
      ]);
      expect(result.gain, 35.0);
      expect(result.loss, 5.0);
    });

    test('empty input has no change', () {
      final result = TrackingFormatters.elevationChange(const []);
      expect(result.gain, 0);
      expect(result.loss, 0);
    });
  });

  group('TrackingFormatters.trailToTrackPoints', () {
    test('skips invalid coordinates instead of throwing', () {
      final points = TrackingFormatters.trailToTrackPoints([
        (latitude: 28.2, longitude: 83.9, altitude: 800.0),
        (latitude: 95.0, longitude: 83.9, altitude: 900.0),
        (latitude: 28.3, longitude: 83.95, altitude: double.nan),
      ]);
      expect(points.length, 2);
      expect(points.first.elevationMeters, 800.0);
      expect(points.last.elevationMeters, isNull);
    });
  });
}
