import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/models/trail_risk_assessment.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/models/weather_info.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/services/trail_risk_engine.dart';

void main() {
  group('TrailRiskEngine Deterministic Rules Tests', () {
    test('normal warm weather yields Low Risk level and zero active triggers', () {
      final weather = WeatherData(
        tempCelsius: 18.0,
        condition: 'Clear',
        description: 'Sunny sky',
        icon: '01d',
        windSpeedKmH: 10.0,
        humidityPercent: 45,
        precipitationMm: 0.0,
        visibilityMeters: 10000,
        pressureHpa: 1013,
        altitudeMeters: 1500,
        fetchedAt: DateTime.now(),
      );

      final assessment = TrailRiskEngine.evaluateRisk(
        weather: weather,
        altitudeMeters: 1500,
      );

      expect(assessment.overallLevel, TrailRiskLevel.low);
      expect(assessment.activeTriggers, isEmpty);
    });

    test('sub-zero temp + high wind at >3000m triggers Severe Hypothermia Risk', () {
      final weather = WeatherData(
        tempCelsius: -6.0,
        condition: 'Windy Cold',
        description: 'Biting winds',
        icon: '13d',
        windSpeedKmH: 40.0,
        humidityPercent: 70,
        precipitationMm: 0.0,
        visibilityMeters: 8000,
        pressureHpa: 700,
        altitudeMeters: 3800,
        fetchedAt: DateTime.now(),
      );

      final assessment = TrailRiskEngine.evaluateRisk(
        weather: weather,
        altitudeMeters: 3800,
      );

      expect(assessment.overallLevel, TrailRiskLevel.severe);
      expect(assessment.activeTriggers.any((t) => t.type == HazardType.hypothermia), isTrue);
    });

    test('heavy snow at 4130m triggers Severe Avalanche & Snow Hazard', () {
      final weather = WeatherData(
        tempCelsius: -4.0,
        condition: 'Heavy Snow',
        description: 'Continuous mountain snow',
        icon: '13d',
        windSpeedKmH: 25.0,
        humidityPercent: 90,
        precipitationMm: 20.0,
        visibilityMeters: 2000,
        pressureHpa: 650,
        altitudeMeters: 4130,
        fetchedAt: DateTime.now(),
      );

      final assessment = TrailRiskEngine.evaluateRisk(
        weather: weather,
        altitudeMeters: 4130,
      );

      expect(assessment.overallLevel, TrailRiskLevel.severe);
      expect(assessment.activeTriggers.any((t) => t.type == HazardType.avalanche), isTrue);
    });

    test('heavy rain (>25mm) triggers Landslide Hazard', () {
      final weather = WeatherData(
        tempCelsius: 14.0,
        condition: 'Heavy Rain',
        description: 'Tropical downpour',
        icon: '09d',
        windSpeedKmH: 20.0,
        humidityPercent: 95,
        precipitationMm: 30.0,
        visibilityMeters: 4000,
        pressureHpa: 980,
        altitudeMeters: 2000,
        fetchedAt: DateTime.now(),
      );

      final assessment = TrailRiskEngine.evaluateRisk(
        weather: weather,
        altitudeMeters: 2000,
      );

      expect(assessment.overallLevel, TrailRiskLevel.severe);
      expect(assessment.activeTriggers.any((t) => t.type == HazardType.landslide), isTrue);
    });

    test('gale winds (>50 km/h) triggers Severe High Winds Hazard', () {
      final weather = WeatherData(
        tempCelsius: 5.0,
        condition: 'Windy',
        description: 'Ridge gale',
        icon: '50d',
        windSpeedKmH: 55.0,
        humidityPercent: 50,
        precipitationMm: 0.0,
        visibilityMeters: 10000,
        pressureHpa: 800,
        altitudeMeters: 3500,
        fetchedAt: DateTime.now(),
      );

      final assessment = TrailRiskEngine.evaluateRisk(
        weather: weather,
        altitudeMeters: 3500,
      );

      expect(assessment.overallLevel, TrailRiskLevel.severe);
      expect(assessment.activeTriggers.any((t) => t.type == HazardType.highWinds), isTrue);
    });

    test('low visibility (<500m) triggers Severe Blizzard/Fog Hazard', () {
      final weather = WeatherData(
        tempCelsius: 0.0,
        condition: 'Fog',
        description: 'Dense fog',
        icon: '50d',
        windSpeedKmH: 10.0,
        humidityPercent: 99,
        precipitationMm: 0.0,
        visibilityMeters: 300,
        pressureHpa: 750,
        altitudeMeters: 3000,
        fetchedAt: DateTime.now(),
      );

      final assessment = TrailRiskEngine.evaluateRisk(
        weather: weather,
        altitudeMeters: 3000,
      );

      expect(assessment.overallLevel, TrailRiskLevel.severe);
      expect(assessment.activeTriggers.any((t) => t.type == HazardType.blizzard), isTrue);
    });
  });
}
