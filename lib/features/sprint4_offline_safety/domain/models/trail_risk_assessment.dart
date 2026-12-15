import 'weather_info.dart';

enum TrailRiskLevel {
  low('Normal Trail Conditions', '🟢', 'Low Risk — Safe for trekking with standard safety gear.'),
  moderate('Caution Advised', '🟡', 'Moderate Risk — Exercise caution. Check altitude & temperature.'),
  high('Hazard Warning', '🟠', 'High Risk — Adverse weather or high altitude risk! Take safety precautions.'),
  severe('Dangerous / Extreme Risk', '🔴', 'Severe Risk — Extremely dangerous trail conditions! Do not attempt high passes.');

  final String title;
  final String icon;
  final String summary;

  const TrailRiskLevel(this.title, this.icon, this.summary);
}

enum HazardType {
  hypothermia('Hypothermia / Extreme Cold', '🥶'),
  avalanche('Heavy Snow & Avalanche Risk', '❄️'),
  landslide('Heavy Rain & Landslide Risk', '🌧️'),
  highWinds('Gale Winds on Ridge', '💨'),
  blizzard('Zero Visibility / Blizzard Storm', '🌩️');

  final String label;
  final String icon;

  const HazardType(this.label, this.icon);
}

class HazardTrigger {
  final HazardType type;
  final TrailRiskLevel level;
  final String title;
  final String description;
  final String recommendation;

  const HazardTrigger({
    required this.type,
    required this.level,
    required this.title,
    required this.description,
    required this.recommendation,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'level': level.name,
      'title': title,
      'description': description,
      'recommendation': recommendation,
    };
  }

  factory HazardTrigger.fromMap(Map<String, dynamic> map) {
    return HazardTrigger(
      type: HazardType.values.firstWhere(
        (h) => h.name == map['type'],
        orElse: () => HazardType.hypothermia,
      ),
      level: TrailRiskLevel.values.firstWhere(
        (l) => l.name == map['level'],
        orElse: () => TrailRiskLevel.low,
      ),
      title: map['title'] as String? ?? 'Hazard Warning',
      description: map['description'] as String? ?? '',
      recommendation: map['recommendation'] as String? ?? 'Stay cautious.',
    );
  }
}

class TrailRiskAssessment {
  final TrailRiskLevel overallLevel;
  final List<HazardTrigger> activeTriggers;
  final DateTime evaluatedAt;
  final int altitudeMeters;
  final WeatherData weather;
  final bool isCachedData;

  const TrailRiskAssessment({
    required this.overallLevel,
    required this.activeTriggers,
    required this.evaluatedAt,
    required this.altitudeMeters,
    required this.weather,
    this.isCachedData = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'overallLevel': overallLevel.name,
      'activeTriggers': activeTriggers.map((t) => t.toMap()).toList(),
      'evaluatedAt': evaluatedAt.toIso8601String(),
      'altitudeMeters': altitudeMeters,
      'weather': weather.toMap(),
      'isCachedData': isCachedData,
    };
  }

  factory TrailRiskAssessment.fromMap(Map<String, dynamic> map) {
    final rawTriggers = map['activeTriggers'] as List? ?? [];
    return TrailRiskAssessment(
      overallLevel: TrailRiskLevel.values.firstWhere(
        (l) => l.name == map['overallLevel'],
        orElse: () => TrailRiskLevel.low,
      ),
      activeTriggers: rawTriggers
          .map((t) => HazardTrigger.fromMap(t as Map<String, dynamic>))
          .toList(),
      evaluatedAt: DateTime.tryParse(map['evaluatedAt'] as String? ?? '') ?? DateTime.now(),
      altitudeMeters: (map['altitudeMeters'] as num? ?? 3000).toInt(),
      weather: WeatherData.fromMap(map['weather'] as Map<String, dynamic>? ?? {}),
      isCachedData: map['isCachedData'] as bool? ?? false,
    );
  }
}
