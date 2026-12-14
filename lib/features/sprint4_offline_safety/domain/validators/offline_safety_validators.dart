import '../models/offline_region.dart';
import '../models/safety_poi.dart';
import '../models/weather_info.dart';

class OfflineSafetyValidators {
  /// Validates if an offline map region download request has valid bounds and estimated storage size.
  static String? validateRegionDownload({
    required LatLngBounds bounds,
    required double estimatedSizeMb,
    required double availableStorageMb,
    required bool isAlreadyDownloaded,
  }) {
    if (!bounds.isValid) {
      return 'Invalid region geographic coordinates or bounding box.';
    }

    if (isAlreadyDownloaded) {
      return 'This region map is already downloaded and saved offline.';
    }

    if (estimatedSizeMb > availableStorageMb) {
      return 'Insufficient device storage. Required: ${estimatedSizeMb.toStringAsFixed(1)} MB, Available: ${availableStorageMb.toStringAsFixed(1)} MB.';
    }

    if (estimatedSizeMb <= 0) {
      return 'Invalid region size estimation.';
    }

    return null;
  }

  /// Validates safety POI coordinates and required details.
  static String? validateSafetyPOI(SafetyPOI poi) {
    if (poi.name.trim().isEmpty) {
      return 'POI name cannot be empty.';
    }

    if (poi.latitude < -90 || poi.latitude > 90) {
      return 'Invalid POI latitude: ${poi.latitude}';
    }

    if (poi.longitude < -180 || poi.longitude > 180) {
      return 'Invalid POI longitude: ${poi.longitude}';
    }

    if (poi.altitudeMeters < 0 || poi.altitudeMeters > 8849) {
      return 'Altitude out of valid range (0-8,849m): ${poi.altitudeMeters}m';
    }

    return null;
  }

  /// Validates weather data thresholds for reasonable inputs.
  static String? validateWeatherData(WeatherData data) {
    if (data.tempCelsius < -60 || data.tempCelsius > 60) {
      return 'Unrealistic temperature value: ${data.tempCelsius}°C';
    }

    if (data.windSpeedKmH < 0 || data.windSpeedKmH > 250) {
      return 'Unrealistic wind speed value: ${data.windSpeedKmH} km/h';
    }

    if (data.altitudeMeters < 0 || data.altitudeMeters > 9000) {
      return 'Altitude out of Nepal mountain range (0-9000m): ${data.altitudeMeters}m';
    }

    return null;
  }
}
