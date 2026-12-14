import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/models/offline_region.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/models/safety_poi.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/models/weather_info.dart';
import 'package:khojmarga/features/sprint4_offline_safety/domain/validators/offline_safety_validators.dart';

void main() {
  group('OfflineSafetyValidators Tests', () {
    test('validateRegionDownload returns null for valid download request', () {
      const bounds = LatLngBounds(south: 28.2, west: 83.7, north: 28.6, east: 84.0);
      final error = OfflineSafetyValidators.validateRegionDownload(
        bounds: bounds,
        estimatedSizeMb: 40.0,
        availableStorageMb: 500.0,
        isAlreadyDownloaded: false,
      );
      expect(error, isNull);
    });

    test('validateRegionDownload rejects already downloaded regions', () {
      const bounds = LatLngBounds(south: 28.2, west: 83.7, north: 28.6, east: 84.0);
      final error = OfflineSafetyValidators.validateRegionDownload(
        bounds: bounds,
        estimatedSizeMb: 40.0,
        availableStorageMb: 500.0,
        isAlreadyDownloaded: true,
      );
      expect(error, contains('already downloaded'));
    });

    test('validateRegionDownload rejects insufficient device storage', () {
      const bounds = LatLngBounds(south: 28.2, west: 83.7, north: 28.6, east: 84.0);
      final error = OfflineSafetyValidators.validateRegionDownload(
        bounds: bounds,
        estimatedSizeMb: 100.0,
        availableStorageMb: 30.0,
        isAlreadyDownloaded: false,
      );
      expect(error, contains('Insufficient device storage'));
    });

    test('validateSafetyPOI rejects empty POI name or invalid coordinates', () {
      const invalidPOI = SafetyPOI(
        id: 'poi-1',
        name: '',
        type: SafetyPOIType.healthPost,
        latitude: 120.0, // Invalid lat > 90
        longitude: 83.8,
        altitudeMeters: 2000,
        regionId: 'annapurna',
        description: 'Test clinic',
        contactPhone: '+977',
        operatingHours: '24/7',
        notes: 'Test',
      );

      final error = OfflineSafetyValidators.validateSafetyPOI(invalidPOI);
      expect(error, isNotNull);
    });

    test('validateWeatherData rejects unrealistic weather metrics', () {
      final invalidWeather = WeatherData(
        tempCelsius: 120.0, // Unrealistic temperature
        condition: 'Clear',
        description: '',
        icon: '01d',
        windSpeedKmH: 10.0,
        humidityPercent: 50,
        precipitationMm: 0.0,
        visibilityMeters: 10000,
        pressureHpa: 1013,
        altitudeMeters: 3000,
        fetchedAt: DateTime.now(),
      );

      final error = OfflineSafetyValidators.validateWeatherData(invalidWeather);
      expect(error, contains('Unrealistic temperature'));
    });
  });
}
