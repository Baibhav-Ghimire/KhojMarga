import '../../domain/models/weather_info.dart';
import '../datasources/local_offline_cache.dart';
import '../datasources/openweather_api_client.dart';

abstract class WeatherRepository {
  Future<WeatherForecastResponse> getWeatherForRegion({
    required String regionName,
    required double latitude,
    required double longitude,
    int altitudeMeters = 3500,
    bool forceRefresh = false,
  });

  Future<WeatherForecastResponse?> getCachedWeather(String regionName);
}

class DefaultWeatherRepository implements WeatherRepository {
  final OpenWeatherApiClient _apiClient;
  final LocalOfflineCache _cache;

  DefaultWeatherRepository({
    OpenWeatherApiClient? apiClient,
    LocalOfflineCache? cache,
  })  : _apiClient = apiClient ?? OpenWeatherApiClient(),
        _cache = cache ?? LocalOfflineCache();

  @override
  Future<WeatherForecastResponse> getWeatherForRegion({
    required String regionName,
    required double latitude,
    required double longitude,
    int altitudeMeters = 3500,
    bool forceRefresh = false,
  }) async {
    // Check cached forecast first unless forceRefresh is true
    if (!forceRefresh) {
      final cached = await _cache.getCachedWeather(regionName);
      if (cached != null && !cached.current.isStale) {
        return cached;
      }
    }

    try {
      // Fetch live weather from OpenWeatherMap REST API
      final liveWeather = await _apiClient.fetchWeather(
        latitude: latitude,
        longitude: longitude,
        regionName: regionName,
        altitudeMeters: altitudeMeters,
      );

      // Persist to local offline cache
      await _cache.saveCachedWeather(liveWeather);
      return liveWeather;
    } catch (_) {
      // If network fails, return cached forecast even if stale
      final cached = await _cache.getCachedWeather(regionName);
      if (cached != null) {
        return cached;
      }

      // Final fallback if no cache exists
      return _apiClient.fetchWeather(
        latitude: latitude,
        longitude: longitude,
        regionName: regionName,
        altitudeMeters: altitudeMeters,
      );
    }
  }

  @override
  Future<WeatherForecastResponse?> getCachedWeather(String regionName) async {
    return _cache.getCachedWeather(regionName);
  }
}
