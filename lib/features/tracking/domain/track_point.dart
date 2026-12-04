class TrackPoint {
  final double latitude;
  final double longitude;
  final double? elevationMeters;
  final DateTime timestamp;
  final double? horizontalAccuracyMeters;

  TrackPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.elevationMeters,
    this.horizontalAccuracyMeters,
  }) {
    if (!latitude.isFinite || latitude < -90 || latitude > 90) {
      throw ArgumentError.value(
        latitude,
        'latitude',
        'Must be between -90 and 90.',
      );
    }
    if (!longitude.isFinite || longitude < -180 || longitude > 180) {
      throw ArgumentError.value(
        longitude,
        'longitude',
        'Must be between -180 and 180.',
      );
    }
    if (elevationMeters != null && !elevationMeters!.isFinite) {
      throw ArgumentError.value(
        elevationMeters,
        'elevationMeters',
        'Must be finite when provided.',
      );
    }
    if (horizontalAccuracyMeters != null &&
        (!horizontalAccuracyMeters!.isFinite ||
            horizontalAccuracyMeters! < 0)) {
      throw ArgumentError.value(
        horizontalAccuracyMeters,
        'horizontalAccuracyMeters',
        'Must be finite and non-negative when provided.',
      );
    }
  }

  factory TrackPoint.fromMap(Map<String, dynamic> map) {
    final latitude = map['latitude'];
    final longitude = map['longitude'];
    final timestamp = map['timestamp'];
    final elevation = map['elevationMeters'];
    final accuracy = map['horizontalAccuracyMeters'];

    if (latitude is! num || longitude is! num) {
      throw const FormatException(
        'Track point latitude and longitude must be numbers.',
      );
    }
    if (timestamp is! DateTime && timestamp is! String) {
      throw const FormatException(
        'Track point timestamp must be a DateTime or ISO-8601 string.',
      );
    }
    if (elevation != null && elevation is! num) {
      throw const FormatException(
        'Track point elevationMeters must be a number when provided.',
      );
    }
    if (accuracy != null && accuracy is! num) {
      throw const FormatException(
        'Track point horizontalAccuracyMeters must be a number when provided.',
      );
    }

    final parsedTimestamp = timestamp is DateTime
        ? timestamp
        : DateTime.tryParse(timestamp as String);
    if (parsedTimestamp == null) {
      throw const FormatException(
        'Track point timestamp must be a valid ISO-8601 value.',
      );
    }

    return TrackPoint(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      timestamp: parsedTimestamp,
      elevationMeters: (elevation as num?)?.toDouble(),
      horizontalAccuracyMeters: (accuracy as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'elevationMeters': elevationMeters,
      'timestamp': timestamp.toUtc().toIso8601String(),
      'horizontalAccuracyMeters': horizontalAccuracyMeters,
    };
  }
}
