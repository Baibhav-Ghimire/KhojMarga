class LatLngBounds {
  final double south;
  final double west;
  final double north;
  final double east;

  const LatLngBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  bool get isValid =>
      south >= -90 &&
      south <= 90 &&
      north >= -90 &&
      north <= 90 &&
      west >= -180 &&
      west <= 180 &&
      east >= -180 &&
      east <= 180 &&
      south <= north;

  bool contains(double lat, double lng) {
    return lat >= south && lat <= north && lng >= west && lng <= east;
  }

  Map<String, dynamic> toMap() {
    return {'south': south, 'west': west, 'north': north, 'east': east};
  }

  factory LatLngBounds.fromMap(Map<String, dynamic> map) {
    return LatLngBounds(
      south: (map['south'] as num).toDouble(),
      west: (map['west'] as num).toDouble(),
      north: (map['north'] as num).toDouble(),
      east: (map['east'] as num).toDouble(),
    );
  }
}

class OfflineRegion {
  final String id;
  final String name;
  final String trekId;
  final LatLngBounds bounds;
  final double estimatedSizeMb;
  final double downloadedSizeMb;
  final bool isDownloaded;
  final bool isDownloading;
  final double progress; // 0.0 to 1.0
  final DateTime? downloadedAt;
  final DateTime? lastUpdated;
  final String? errorMessage;

  const OfflineRegion({
    required this.id,
    required this.name,
    required this.trekId,
    required this.bounds,
    required this.estimatedSizeMb,
    this.downloadedSizeMb = 0.0,
    this.isDownloaded = false,
    this.isDownloading = false,
    this.progress = 0.0,
    this.downloadedAt,
    this.lastUpdated,
    this.errorMessage,
  });

  OfflineRegion copyWith({
    String? id,
    String? name,
    String? trekId,
    LatLngBounds? bounds,
    double? estimatedSizeMb,
    double? downloadedSizeMb,
    bool? isDownloaded,
    bool? isDownloading,
    double? progress,
    DateTime? downloadedAt,
    DateTime? lastUpdated,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OfflineRegion(
      id: id ?? this.id,
      name: name ?? this.name,
      trekId: trekId ?? this.trekId,
      bounds: bounds ?? this.bounds,
      estimatedSizeMb: estimatedSizeMb ?? this.estimatedSizeMb,
      downloadedSizeMb: downloadedSizeMb ?? this.downloadedSizeMb,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isDownloading: isDownloading ?? this.isDownloading,
      progress: progress ?? this.progress,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'trekId': trekId,
      'bounds': bounds.toMap(),
      'estimatedSizeMb': estimatedSizeMb,
      'downloadedSizeMb': downloadedSizeMb,
      'isDownloaded': isDownloaded,
      'isDownloading': isDownloading,
      'progress': progress,
      'downloadedAt': downloadedAt?.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
      'errorMessage': errorMessage,
    };
  }

  factory OfflineRegion.fromMap(Map<String, dynamic> map) {
    return OfflineRegion(
      id: map['id'] as String,
      name: map['name'] as String,
      trekId: map['trekId'] as String,
      bounds: LatLngBounds.fromMap(map['bounds'] as Map<String, dynamic>),
      estimatedSizeMb: (map['estimatedSizeMb'] as num).toDouble(),
      downloadedSizeMb: (map['downloadedSizeMb'] as num? ?? 0.0).toDouble(),
      isDownloaded: map['isDownloaded'] as bool? ?? false,
      isDownloading: map['isDownloading'] as bool? ?? false,
      progress: (map['progress'] as num? ?? 0.0).toDouble(),
      downloadedAt: map['downloadedAt'] != null
          ? DateTime.tryParse(map['downloadedAt'] as String)
          : null,
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.tryParse(map['lastUpdated'] as String)
          : null,
      errorMessage: map['errorMessage'] as String?,
    );
  }
}
