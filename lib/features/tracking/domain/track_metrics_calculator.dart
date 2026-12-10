import 'dart:math' as math;

import 'track_point.dart';
import 'tracking_metrics.dart';

class TrackMetricsCalculator {
  static const double earthRadiusMeters = 6371000;

  final double elevationDeadbandMeters;
  final double movingSpeedThresholdMps;

  TrackPoint? _firstPoint;
  TrackPoint? _lastPoint;
  double _distanceMeters = 0;
  double _elevationGainMeters = 0;
  double _elevationLossMeters = 0;
  double? _elevationReferenceMeters;
  Duration _movingDuration = Duration.zero;
  double _currentSpeedMps = 0;

  TrackMetricsCalculator({
    this.elevationDeadbandMeters = 2.5,
    this.movingSpeedThresholdMps = 0.5,
  }) {
    if (!elevationDeadbandMeters.isFinite || elevationDeadbandMeters < 0) {
      throw ArgumentError.value(
        elevationDeadbandMeters,
        'elevationDeadbandMeters',
        'Must be finite and non-negative.',
      );
    }
    if (!movingSpeedThresholdMps.isFinite || movingSpeedThresholdMps < 0) {
      throw ArgumentError.value(
        movingSpeedThresholdMps,
        'movingSpeedThresholdMps',
        'Must be finite and non-negative.',
      );
    }
  }

  TrackingMetrics get metrics {
    final first = _firstPoint;
    final last = _lastPoint;
    final elapsed = first == null || last == null
        ? Duration.zero
        : last.timestamp.difference(first.timestamp);
    final elapsedSeconds =
        elapsed.inMicroseconds / Duration.microsecondsPerSecond;

    return TrackingMetrics(
      distanceMeters: _distanceMeters,
      elevationGainMeters: _elevationGainMeters,
      elevationLossMeters: _elevationLossMeters,
      elapsedDuration: elapsed.isNegative ? Duration.zero : elapsed,
      movingDuration: _movingDuration,
      currentSpeedMps: _currentSpeedMps,
      averageSpeedMps: elapsedSeconds > 0
          ? _distanceMeters / elapsedSeconds
          : 0,
    );
  }

  TrackingMetrics calculate(List<TrackPoint> points) {
    reset();
    for (final point in points) {
      addPoint(point);
    }
    return metrics;
  }

  TrackingMetrics addPoint(TrackPoint point) {
    final previous = _lastPoint;
    if (previous == null) {
      _firstPoint = point;
      _lastPoint = point;
      _setElevationReference(point.elevationMeters);
      return metrics;
    }

    _distanceMeters += _haversineDistanceMeters(previous, point);
    _accumulateElevation(point.elevationMeters);

    final elapsed = point.timestamp.difference(previous.timestamp);
    if (elapsed.inMicroseconds > 0) {
      final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
      _currentSpeedMps = _haversineDistanceMeters(previous, point) / seconds;
      if (_currentSpeedMps >= movingSpeedThresholdMps) {
        _movingDuration += elapsed;
      }
    } else {
      _currentSpeedMps = 0;
    }

    _lastPoint = point;
    return metrics;
  }

  void reset() {
    _firstPoint = null;
    _lastPoint = null;
    _distanceMeters = 0;
    _elevationGainMeters = 0;
    _elevationLossMeters = 0;
    _elevationReferenceMeters = null;
    _movingDuration = Duration.zero;
    _currentSpeedMps = 0;
  }

  void _setElevationReference(double? elevationMeters) {
    if (elevationMeters != null) {
      _elevationReferenceMeters = elevationMeters;
    }
  }

  void _accumulateElevation(double? elevationMeters) {
    if (elevationMeters == null) return;

    final reference = _elevationReferenceMeters;
    if (reference == null) {
      _elevationReferenceMeters = elevationMeters;
      return;
    }

    final difference = elevationMeters - reference;
    if (difference > elevationDeadbandMeters) {
      _elevationGainMeters += difference;
      _elevationReferenceMeters = elevationMeters;
    } else if (difference < -elevationDeadbandMeters) {
      _elevationLossMeters += -difference;
      _elevationReferenceMeters = elevationMeters;
    }
  }

  double _haversineDistanceMeters(TrackPoint from, TrackPoint to) {
    final lat1 = _degreesToRadians(from.latitude);
    final lat2 = _degreesToRadians(to.latitude);
    final deltaLat = lat2 - lat1;
    final deltaLon = _degreesToRadians(to.longitude - from.longitude);

    final haversine =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    final clamped = haversine.clamp(0.0, 1.0);
    return 2 * earthRadiusMeters * math.asin(math.sqrt(clamped));
  }

  double _degreesToRadians(double degrees) => degrees * math.pi / 180;
}
