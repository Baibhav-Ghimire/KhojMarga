class WeatherData {
  final double tempCelsius;
  final String condition;
  final String description;
  final String icon;
  final double windSpeedKmH;
  final int humidityPercent;
  final double precipitationMm;
  final int visibilityMeters;
  final int pressureHpa;
  final int altitudeMeters;
  final DateTime fetchedAt;
  final bool isCached;

  const WeatherData({
    required this.tempCelsius,
    required this.condition,
    required this.description,
    required this.icon,
    required this.windSpeedKmH,
    required this.humidityPercent,
    required this.precipitationMm,
    required this.visibilityMeters,
    required this.pressureHpa,
    required this.altitudeMeters,
    required this.fetchedAt,
    this.isCached = false,
  });

  bool get isStale {
    final age = DateTime.now().difference(fetchedAt);
    return age.inHours >= 6; // Considered stale after 6 hours
  }

  String get formattedAge {
    final diff = DateTime.now().difference(fetchedAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hrs ago';
    return '${diff.inDays} days ago';
  }

  Map<String, dynamic> toMap() {
    return {
      'tempCelsius': tempCelsius,
      'condition': condition,
      'description': description,
      'icon': icon,
      'windSpeedKmH': windSpeedKmH,
      'humidityPercent': humidityPercent,
      'precipitationMm': precipitationMm,
      'visibilityMeters': visibilityMeters,
      'pressureHpa': pressureHpa,
      'altitudeMeters': altitudeMeters,
      'fetchedAt': fetchedAt.toIso8601String(),
      'isCached': isCached,
    };
  }

  factory WeatherData.fromMap(Map<String, dynamic> map) {
    return WeatherData(
      tempCelsius: (map['tempCelsius'] as num? ?? 12.0).toDouble(),
      condition: map['condition'] as String? ?? 'Clear',
      description: map['description'] as String? ?? 'Clear sky',
      icon: map['icon'] as String? ?? '01d',
      windSpeedKmH: (map['windSpeedKmH'] as num? ?? 10.0).toDouble(),
      humidityPercent: (map['humidityPercent'] as num? ?? 60).toInt(),
      precipitationMm: (map['precipitationMm'] as num? ?? 0.0).toDouble(),
      visibilityMeters: (map['visibilityMeters'] as num? ?? 10000).toInt(),
      pressureHpa: (map['pressureHpa'] as num? ?? 1013).toInt(),
      altitudeMeters: (map['altitudeMeters'] as num? ?? 3500).toInt(),
      fetchedAt: map['fetchedAt'] != null
          ? DateTime.tryParse(map['fetchedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      isCached: map['isCached'] as bool? ?? false,
    );
  }
}

class DailyForecast {
  final DateTime date;
  final double minTempCelsius;
  final double maxTempCelsius;
  final String condition;
  final String icon;
  final double windSpeedKmH;
  final int precipitationProbPercent;

  const DailyForecast({
    required this.date,
    required this.minTempCelsius,
    required this.maxTempCelsius,
    required this.condition,
    required this.icon,
    required this.windSpeedKmH,
    required this.precipitationProbPercent,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'minTempCelsius': minTempCelsius,
      'maxTempCelsius': maxTempCelsius,
      'condition': condition,
      'icon': icon,
      'windSpeedKmH': windSpeedKmH,
      'precipitationProbPercent': precipitationProbPercent,
    };
  }

  factory DailyForecast.fromMap(Map<String, dynamic> map) {
    return DailyForecast(
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      minTempCelsius: (map['minTempCelsius'] as num? ?? 2.0).toDouble(),
      maxTempCelsius: (map['maxTempCelsius'] as num? ?? 14.0).toDouble(),
      condition: map['condition'] as String? ?? 'Clear',
      icon: map['icon'] as String? ?? '01d',
      windSpeedKmH: (map['windSpeedKmH'] as num? ?? 15.0).toDouble(),
      precipitationProbPercent:
          (map['precipitationProbPercent'] as num? ?? 10).toInt(),
    );
  }
}

class WeatherForecastResponse {
  final String regionName;
  final double latitude;
  final double longitude;
  final WeatherData current;
  final List<DailyForecast> forecast;
  final DateTime fetchedAt;
  final bool isCached;

  const WeatherForecastResponse({
    required this.regionName,
    required this.latitude,
    required this.longitude,
    required this.current,
    required this.forecast,
    required this.fetchedAt,
    this.isCached = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'regionName': regionName,
      'latitude': latitude,
      'longitude': longitude,
      'current': current.toMap(),
      'forecast': forecast.map((f) => f.toMap()).toList(),
      'fetchedAt': fetchedAt.toIso8601String(),
      'isCached': isCached,
    };
  }

  factory WeatherForecastResponse.fromMap(Map<String, dynamic> map) {
    final rawForecast = map['forecast'] as List? ?? [];
    return WeatherForecastResponse(
      regionName: map['regionName'] as String? ?? 'Himalayas',
      latitude: (map['latitude'] as num? ?? 28.3949).toDouble(),
      longitude: (map['longitude'] as num? ?? 84.1240).toDouble(),
      current: WeatherData.fromMap(map['current'] as Map<String, dynamic>? ?? {}),
      forecast: rawForecast
          .map((f) => DailyForecast.fromMap(f as Map<String, dynamic>))
          .toList(),
      fetchedAt: DateTime.tryParse(map['fetchedAt'] as String? ?? '') ?? DateTime.now(),
      isCached: map['isCached'] as bool? ?? false,
    );
  }
}
