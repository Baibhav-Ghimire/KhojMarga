class TrailPoint {
  final double latitude;
  final double longitude;
  final double altitudeMeters;
  final String? title;
  final double? kilometerMarker;

  const TrailPoint({
    required this.latitude,
    required this.longitude,
    required this.altitudeMeters,
    this.title,
    this.kilometerMarker,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'altitudeMeters': altitudeMeters,
      if (title != null) 'title': title,
      if (kilometerMarker != null) 'kilometerMarker': kilometerMarker,
    };
  }

  factory TrailPoint.fromMap(Map<String, dynamic> map) {
    return TrailPoint(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      altitudeMeters: (map['altitudeMeters'] as num).toDouble(),
      title: map['title'] as String?,
      kilometerMarker: (map['kilometerMarker'] as num?)?.toDouble(),
    );
  }
}

class TrailGeometry {
  final String trekId;
  final String trekName;
  final String region;
  final double totalDistanceKm;
  final int maxAltitudeMeters;
  final List<TrailPoint> points;
  final bool isOfflineAvailable;

  const TrailGeometry({
    required this.trekId,
    required this.trekName,
    required this.region,
    required this.totalDistanceKm,
    required this.maxAltitudeMeters,
    required this.points,
    this.isOfflineAvailable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'trekId': trekId,
      'trekName': trekName,
      'region': region,
      'totalDistanceKm': totalDistanceKm,
      'maxAltitudeMeters': maxAltitudeMeters,
      'points': points.map((p) => p.toMap()).toList(),
      'isOfflineAvailable': isOfflineAvailable,
    };
  }

  factory TrailGeometry.fromMap(Map<String, dynamic> map) {
    final rawPoints = map['points'] as List? ?? [];
    return TrailGeometry(
      trekId: map['trekId'] as String,
      trekName: map['trekName'] as String? ?? 'Trek Trail',
      region: map['region'] as String? ?? 'Himalayas',
      totalDistanceKm: (map['totalDistanceKm'] as num? ?? 0.0).toDouble(),
      maxAltitudeMeters: (map['maxAltitudeMeters'] as num? ?? 4000).toInt(),
      points: rawPoints
          .map((p) => TrailPoint.fromMap(p as Map<String, dynamic>))
          .toList(),
      isOfflineAvailable: map['isOfflineAvailable'] as bool? ?? true,
    );
  }
}
