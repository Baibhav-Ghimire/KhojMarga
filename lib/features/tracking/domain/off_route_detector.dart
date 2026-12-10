import 'dart:math' as math;

import 'track_metrics_calculator.dart';
import 'track_point.dart';

class OffRouteDetector {
  static const double defaultThresholdMeters = 50;

  final double thresholdMeters;

  OffRouteDetector({this.thresholdMeters = defaultThresholdMeters}) {
    if (!thresholdMeters.isFinite || thresholdMeters < 0) {
      throw ArgumentError.value(
        thresholdMeters,
        'thresholdMeters',
        'Must be finite and non-negative.',
      );
    }
  }

  /// Returns null when no route points are available.
  double? distanceToPolylineMeters({
    required TrackPoint point,
    required List<TrackPoint> polyline,
  }) {
    if (polyline.isEmpty) return null;
    if (polyline.length == 1) {
      return _distanceMeters(point, polyline.single);
    }

    var minimumDistance = double.infinity;
    for (var index = 0; index < polyline.length - 1; index++) {
      final distance = _distanceToSegmentMeters(
        point,
        polyline[index],
        polyline[index + 1],
      );
      if (distance < minimumDistance) minimumDistance = distance;
    }
    return minimumDistance;
  }

  bool isOffRoute({
    required TrackPoint point,
    required List<TrackPoint> polyline,
    double? thresholdMeters,
  }) {
    final threshold = thresholdMeters ?? this.thresholdMeters;
    if (!threshold.isFinite || threshold < 0) {
      throw ArgumentError.value(
        threshold,
        'thresholdMeters',
        'Must be finite and non-negative.',
      );
    }
    final distance = distanceToPolylineMeters(point: point, polyline: polyline);
    return distance != null && distance > threshold;
  }

  double _distanceToSegmentMeters(
    TrackPoint point,
    TrackPoint start,
    TrackPoint end,
  ) {
    final latitudeRadians = _degreesToRadians(point.latitude);
    final startX =
        _longitudeDeltaRadians(start.longitude, point.longitude) *
        math.cos(latitudeRadians) *
        TrackMetricsCalculator.earthRadiusMeters;
    final startY =
        _degreesToRadians(start.latitude - point.latitude) *
        TrackMetricsCalculator.earthRadiusMeters;
    final endX =
        _longitudeDeltaRadians(end.longitude, point.longitude) *
        math.cos(latitudeRadians) *
        TrackMetricsCalculator.earthRadiusMeters;
    final endY =
        _degreesToRadians(end.latitude - point.latitude) *
        TrackMetricsCalculator.earthRadiusMeters;

    final segmentX = endX - startX;
    final segmentY = endY - startY;
    final segmentLengthSquared = segmentX * segmentX + segmentY * segmentY;
    if (segmentLengthSquared == 0) {
      return math.sqrt(startX * startX + startY * startY);
    }

    final projection =
        (-(startX * segmentX + startY * segmentY) / segmentLengthSquared).clamp(
          0.0,
          1.0,
        );
    final closestX = startX + projection * segmentX;
    final closestY = startY + projection * segmentY;
    return math.sqrt(closestX * closestX + closestY * closestY);
  }

  double _distanceMeters(TrackPoint first, TrackPoint second) {
    final lat1 = _degreesToRadians(first.latitude);
    final lat2 = _degreesToRadians(second.latitude);
    final deltaLat = lat2 - lat1;
    final deltaLon = _longitudeDeltaRadians(second.longitude, first.longitude);
    final haversine =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    return 2 *
        TrackMetricsCalculator.earthRadiusMeters *
        math.asin(math.sqrt(haversine.clamp(0.0, 1.0)));
  }

  double _longitudeDeltaRadians(double first, double second) {
    var difference = second - first;
    if (difference > 180) difference -= 360;
    if (difference < -180) difference += 360;
    return _degreesToRadians(difference);
  }

  double _degreesToRadians(double degrees) => degrees * math.pi / 180;
}
