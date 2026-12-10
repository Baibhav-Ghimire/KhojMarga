import 'track_point.dart';
import 'tracking_metrics.dart';

class TrackSession {
  final String id;
  final String userId;
  final String? trekId;
  final String name;
  final DateTime startedAt;
  final DateTime? endedAt;
  final TrackingMetrics metrics;
  final List<TrackPoint> points;
  final String gpxData;

  TrackSession({
    required this.id,
    required this.userId,
    this.trekId,
    required this.name,
    required this.startedAt,
    this.endedAt,
    required this.metrics,
    required List<TrackPoint> points,
    this.gpxData = '',
  }) : points = List.unmodifiable(points) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Must not be empty.');
    }
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
    if (endedAt != null && endedAt!.isBefore(startedAt)) {
      throw ArgumentError.value(
        endedAt,
        'endedAt',
        'Must not be before startedAt.',
      );
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'trekId': trekId,
      'name': name,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'endedAt': endedAt?.toUtc().toIso8601String(),
      'metrics': {
        'distanceMeters': metrics.distanceMeters,
        'elevationGainMeters': metrics.elevationGainMeters,
        'elevationLossMeters': metrics.elevationLossMeters,
        'elapsedDurationMicroseconds': metrics.elapsedDuration.inMicroseconds,
        'movingDurationMicroseconds': metrics.movingDuration.inMicroseconds,
        'currentSpeedMps': metrics.currentSpeedMps,
        'averageSpeedMps': metrics.averageSpeedMps,
      },
      'points': points.map((point) => point.toMap()).toList(growable: false),
      'gpxData': gpxData,
    };
  }

  factory TrackSession.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final userId = map['userId'];
    final name = map['name'];
    final trekId = map['trekId'];
    final startedAt = _parseDateTime(map['startedAt'], 'startedAt');
    final endedAtValue = map['endedAt'];
    final endedAt = endedAtValue == null
        ? null
        : _parseDateTime(endedAtValue, 'endedAt');
    final rawMetrics = map['metrics'];
    final rawPoints = map['points'];
    final gpxData = map['gpxData'] ?? '';

    if (id is! String || userId is! String || name is! String) {
      throw const FormatException(
        'Track session id, userId, and name must be strings.',
      );
    }
    if (trekId != null && trekId is! String) {
      throw const FormatException(
        'Track session trekId must be a string when provided.',
      );
    }
    if (rawMetrics is! Map) {
      throw const FormatException('Track session metrics must be a map.');
    }
    if (rawPoints is! List) {
      throw const FormatException('Track session points must be a list.');
    }
    if (gpxData is! String) {
      throw const FormatException('Track session gpxData must be a string.');
    }

    return TrackSession(
      id: id,
      userId: userId,
      trekId: trekId as String?,
      name: name,
      startedAt: startedAt,
      endedAt: endedAt,
      metrics: _metricsFromMap(Map<String, dynamic>.from(rawMetrics)),
      points: rawPoints
          .map((point) {
            if (point is! Map) {
              throw const FormatException('Each track point must be a map.');
            }
            return TrackPoint.fromMap(Map<String, dynamic>.from(point));
          })
          .toList(growable: false),
      gpxData: gpxData,
    );
  }

  static TrackingMetrics _metricsFromMap(Map<String, dynamic> map) {
    double readNumber(String key) {
      final value = map[key];
      if (value is! num || !value.toDouble().isFinite) {
        throw FormatException(
          'Track session metric "$key" must be a finite number.',
        );
      }
      return value.toDouble();
    }

    int readDuration(String key) {
      final value = map[key];
      if (value is! int || value < 0) {
        throw FormatException(
          'Track session metric "$key" must be a non-negative integer.',
        );
      }
      return value;
    }

    return TrackingMetrics(
      distanceMeters: readNumber('distanceMeters'),
      elevationGainMeters: readNumber('elevationGainMeters'),
      elevationLossMeters: readNumber('elevationLossMeters'),
      elapsedDuration: Duration(
        microseconds: readDuration('elapsedDurationMicroseconds'),
      ),
      movingDuration: Duration(
        microseconds: readDuration('movingDurationMicroseconds'),
      ),
      currentSpeedMps: readNumber('currentSpeedMps'),
      averageSpeedMps: readNumber('averageSpeedMps'),
    );
  }

  static DateTime _parseDateTime(dynamic value, String field) {
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Track session "$field" must be a valid date/time.');
  }
}
