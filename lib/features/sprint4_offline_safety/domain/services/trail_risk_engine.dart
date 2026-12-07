import '../models/trail_risk_assessment.dart';
import '../models/weather_info.dart';

class TrailRiskEngine {
  /// Evaluates current weather conditions, trail altitude, and active environmental factors
  /// to produce a deterministic, rule-based TrailRiskAssessment.
  static TrailRiskAssessment evaluateRisk({
    required WeatherData weather,
    required int altitudeMeters,
  }) {
    final triggers = <HazardTrigger>[];

    final temp = weather.tempCelsius;
    final wind = weather.windSpeedKmH;
    final precip = weather.precipitationMm;
    final cond = weather.condition.toLowerCase();
    final desc = weather.description.toLowerCase();
    final vis = weather.visibilityMeters;

    // Rule 1: Hypothermia & Cold Risk
    if (temp <= -10 || (temp <= -2 && wind >= 30 && altitudeMeters >= 3000)) {
      triggers.add(const HazardTrigger(
        type: HazardType.hypothermia,
        level: TrailRiskLevel.severe,
        title: 'Severe Hypothermia Risk',
        description: 'Sub-zero temperatures and high wind chill detected at high altitude.',
        recommendation: 'Dress in extreme thermal layers. Seek shelter or descend immediately if frostbite or numbness starts.',
      ));
    } else if (temp <= 0 || (temp <= 5 && wind >= 25 && altitudeMeters >= 2500)) {
      triggers.add(const HazardTrigger(
        type: HazardType.hypothermia,
        level: TrailRiskLevel.high,
        title: 'High Hypothermia Hazard',
        description: 'Freezing conditions with strong winds.',
        recommendation: 'Wear windproof outer shells, thermal gloves, and insulated headwear.',
      ));
    } else if (temp <= 5 && altitudeMeters >= 3000) {
      triggers.add(const HazardTrigger(
        type: HazardType.hypothermia,
        level: TrailRiskLevel.moderate,
        title: 'Cold Weather Caution',
        description: 'Chilly high-altitude climate.',
        recommendation: 'Keep dry, layer up, and stay well hydrated.',
      ));
    }

    // Rule 2: Heavy Snow & Avalanche Hazard
    final isSnowing = cond.contains('snow') || desc.contains('snow') || cond.contains('sleet');
    if (isSnowing && (precip >= 15 || temp <= -2) && altitudeMeters >= 3500) {
      triggers.add(const HazardTrigger(
        type: HazardType.avalanche,
        level: TrailRiskLevel.severe,
        title: 'Severe Snow & Avalanche Threat',
        description: 'Heavy snowfall on high mountain passes (over 3,500m).',
        recommendation: 'Do NOT cross high passes (e.g. Thorong La, Cho La, Larkya La). Turn back to teahouse.',
      ));
    } else if (isSnowing && altitudeMeters >= 2800) {
      triggers.add(const HazardTrigger(
        type: HazardType.avalanche,
        level: TrailRiskLevel.high,
        title: 'Snowfall Trail Hazard',
        description: 'Accumulating snow obscuring trail markers.',
        recommendation: 'Stay on main marked trails. Avoid steep exposed snow gullies.',
      ));
    }

    // Rule 3: Heavy Rain, Landslide & Flash Flood Hazard
    final isRaining = cond.contains('rain') || cond.contains('storm') || desc.contains('rain') || precip > 5;
    if (isRaining && (precip >= 25 || cond.contains('thunderstorm') || cond.contains('heavy'))) {
      triggers.add(const HazardTrigger(
        type: HazardType.landslide,
        level: TrailRiskLevel.severe,
        title: 'Severe Landslide & Torrent Alert',
        description: 'Heavy downpour on steep mountain slopes causing soil instability and swollen streams.',
        recommendation: 'Watch for falling rocks in gorges. Exercise extreme caution near stream crossings.',
      ));
    } else if (isRaining && precip >= 10) {
      triggers.add(const HazardTrigger(
        type: HazardType.landslide,
        level: TrailRiskLevel.high,
        title: 'Heavy Rain & Wet Trail Warning',
        description: 'Slippery trails and mudslide potential.',
        recommendation: 'Use trekking poles and rain covers on backpacks.',
      ));
    } else if (isRaining) {
      triggers.add(const HazardTrigger(
        type: HazardType.landslide,
        level: TrailRiskLevel.moderate,
        title: 'Rainy Trail Caution',
        description: 'Light to moderate rain.',
        recommendation: 'Keep electronics waterproofed and watch footing on wet stone steps.',
      ));
    }

    // Rule 4: High Winds & Gale Force
    if (wind >= 50) {
      triggers.add(const HazardTrigger(
        type: HazardType.highWinds,
        level: TrailRiskLevel.severe,
        title: 'Gale Force Ridge Winds',
        description: 'Exceedingly high wind speeds (>50 km/h) causing loss of balance on narrow ridges.',
        recommendation: 'Avoid exposed ridges and high view points until wind subsides.',
      ));
    } else if (wind >= 35 && altitudeMeters >= 3200) {
      triggers.add(const HazardTrigger(
        type: HazardType.highWinds,
        level: TrailRiskLevel.high,
        title: 'High Altitude Wind Hazard',
        description: 'Strong gusts on exposed high-altitude trails.',
        recommendation: 'Secure loose gear and trekking poles.',
      ));
    }

    // Rule 5: Low Visibility & Blizzard Storm
    if (vis > 0 && vis <= 500) {
      triggers.add(const HazardTrigger(
        type: HazardType.blizzard,
        level: TrailRiskLevel.severe,
        title: 'Zero Visibility / Fog Hazard',
        description: 'Extremely dense fog or blizzard reducing visibility below 500 meters.',
        recommendation: 'Stop hiking if trail markers are lost. Wait for fog to clear or stay with group.',
      ));
    } else if (vis > 0 && vis <= 1500) {
      triggers.add(const HazardTrigger(
        type: HazardType.blizzard,
        level: TrailRiskLevel.moderate,
        title: 'Low Visibility Caution',
        description: 'Reduced visibility due to mist or low clouds.',
        recommendation: 'Keep group members close together.',
      ));
    }

    // Determine Overall Risk Level
    TrailRiskLevel overall = TrailRiskLevel.low;
    if (triggers.any((t) => t.level == TrailRiskLevel.severe)) {
      overall = TrailRiskLevel.severe;
    } else if (triggers.any((t) => t.level == TrailRiskLevel.high)) {
      overall = TrailRiskLevel.high;
    } else if (triggers.any((t) => t.level == TrailRiskLevel.moderate)) {
      overall = TrailRiskLevel.moderate;
    }

    return TrailRiskAssessment(
      overallLevel: overall,
      activeTriggers: triggers,
      evaluatedAt: DateTime.now(),
      altitudeMeters: altitudeMeters,
      weather: weather,
      isCachedData: weather.isCached,
    );
  }
}
