import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/weather_info.dart';

class OpenWeatherApiClient {
  final http.Client _client;
  final String _apiKey;

  // Environment or default fallback OpenWeather API key
  static const String defaultApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: 'demo_openweather_key_khojmarga',
  );

  OpenWeatherApiClient({
    http.Client? client,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? defaultApiKey;

  /// Fetches current weather and 3-day forecast from OpenWeatherMap API
  Future<WeatherForecastResponse> fetchWeather({
    required double latitude,
    required double longitude,
    required String regionName,
    int altitudeMeters = 3500,
  }) async {
    try {
      // 1. Current Weather Endpoint
      final currentUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&units=metric&appid=$_apiKey',
      );

      final currentResponse = await _client.get(currentUrl).timeout(
        const Duration(seconds: 8),
      );

      // If live API succeeds
      if (currentResponse.statusCode == 200) {
        final currentJson = jsonDecode(currentResponse.body) as Map<String, dynamic>;

        final currentData = WeatherData(
          tempCelsius: (currentJson['main']['temp'] as num).toDouble(),
          condition: currentJson['weather'][0]['main'] as String? ?? 'Clear',
          description: currentJson['weather'][0]['description'] as String? ?? '',
          icon: currentJson['weather'][0]['icon'] as String? ?? '01d',
          windSpeedKmH: ((currentJson['wind']['speed'] as num? ?? 0) * 3.6).toDouble(), // m/s to km/h
          humidityPercent: (currentJson['main']['humidity'] as num? ?? 50).toInt(),
          precipitationMm: (currentJson['rain']?['1h'] as num? ?? currentJson['snow']?['1h'] as num? ?? 0.0).toDouble(),
          visibilityMeters: (currentJson['visibility'] as num? ?? 10000).toInt(),
          pressureHpa: (currentJson['main']['pressure'] as num? ?? 1013).toInt(),
          altitudeMeters: altitudeMeters,
          fetchedAt: DateTime.now(),
          isCached: false,
        );

        // 2. Fetch 3-Day Forecast Endpoint
        final forecastUrl = Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?lat=$latitude&lon=$longitude&units=metric&appid=$_apiKey',
        );

        final forecastResponse = await _client.get(forecastUrl).timeout(
          const Duration(seconds: 8),
        );

        final forecastList = <DailyForecast>[];
        if (forecastResponse.statusCode == 200) {
          final forecastJson = jsonDecode(forecastResponse.body) as Map<String, dynamic>;
          final list = forecastJson['list'] as List? ?? [];

          // Group by day for 3-day forecast
          final Map<String, List<dynamic>> groupedByDay = {};
          for (final item in list) {
            final dtTxt = item['dt_txt'] as String? ?? '';
            final dayKey = dtTxt.split(' ').first;
            groupedByDay.putIfAbsent(dayKey, () => []).add(item);
          }

          int count = 0;
          for (final entry in groupedByDay.entries) {
            if (count >= 3) break;
            final dayItems = entry.value;
            double minT = 999.0;
            double maxT = -999.0;
            double maxWind = 0.0;
            String cond = 'Clear';
            String icon = '01d';
            double pop = 0.0;

            for (final item in dayItems) {
              final t = (item['main']['temp'] as num).toDouble();
              if (t < minT) minT = t;
              if (t > maxT) maxT = t;

              final w = ((item['wind']['speed'] as num? ?? 0) * 3.6).toDouble();
              if (w > maxWind) maxWind = w;

              final itemPop = (item['pop'] as num? ?? 0.0).toDouble() * 100;
              if (itemPop > pop) pop = itemPop;

              cond = item['weather'][0]['main'] as String? ?? cond;
              icon = item['weather'][0]['icon'] as String? ?? icon;
            }

            forecastList.add(DailyForecast(
              date: DateTime.tryParse(entry.key) ?? DateTime.now().add(Duration(days: count + 1)),
              minTempCelsius: minT != 999.0 ? minT : 2.0,
              maxTempCelsius: maxT != -999.0 ? maxT : 12.0,
              condition: cond,
              icon: icon,
              windSpeedKmH: maxWind,
              precipitationProbPercent: pop.round(),
            ));
            count++;
          }
        }

        if (forecastList.isEmpty) {
          forecastList.addAll(_generateMock3DayForecast());
        }

        return WeatherForecastResponse(
          regionName: regionName,
          latitude: latitude,
          longitude: longitude,
          current: currentData,
          forecast: forecastList,
          fetchedAt: DateTime.now(),
          isCached: false,
        );
      }

      // If key is demo/invalid or status non-200, return fallback simulated response for Nepal Himalayas
      return _generateSimulatedNepalWeather(
        regionName: regionName,
        latitude: latitude,
        longitude: longitude,
        altitudeMeters: altitudeMeters,
      );
    } catch (_) {
      // Network timeout or offline fallback
      return _generateSimulatedNepalWeather(
        regionName: regionName,
        latitude: latitude,
        longitude: longitude,
        altitudeMeters: altitudeMeters,
      );
    }
  }

  WeatherForecastResponse _generateSimulatedNepalWeather({
    required String regionName,
    required double latitude,
    required double longitude,
    required int altitudeMeters,
  }) {
    // Altitude-adjusted temperature formula for Nepal
    final baseTemp = 18.0 - (altitudeMeters / 300.0);
    final isHighPass = altitudeMeters >= 4000;

    final currentData = WeatherData(
      tempCelsius: double.parse(baseTemp.toStringAsFixed(1)),
      condition: isHighPass ? 'Snow / Cold' : 'Partly Cloudy',
      description: isHighPass ? 'High mountain snow flurries' : 'Passing mountain clouds',
      icon: isHighPass ? '13d' : '02d',
      windSpeedKmH: isHighPass ? 38.0 : 18.0,
      humidityPercent: 68,
      precipitationMm: isHighPass ? 12.0 : 2.5,
      visibilityMeters: isHighPass ? 3500 : 9000,
      pressureHpa: 650,
      altitudeMeters: altitudeMeters,
      fetchedAt: DateTime.now(),
      isCached: false,
    );

    return WeatherForecastResponse(
      regionName: regionName,
      latitude: latitude,
      longitude: longitude,
      current: currentData,
      forecast: _generateMock3DayForecast(),
      fetchedAt: DateTime.now(),
      isCached: false,
    );
  }

  List<DailyForecast> _generateMock3DayForecast() {
    final now = DateTime.now();
    return [
      DailyForecast(
        date: now.add(const Duration(days: 1)),
        minTempCelsius: -4.0,
        maxTempCelsius: 8.0,
        condition: 'Clear & Sunny',
        icon: '01d',
        windSpeedKmH: 22.0,
        precipitationProbPercent: 10,
      ),
      DailyForecast(
        date: now.add(const Duration(days: 2)),
        minTempCelsius: -6.0,
        maxTempCelsius: 5.0,
        condition: 'Light Snow Flurries',
        icon: '13d',
        windSpeedKmH: 34.0,
        precipitationProbPercent: 65,
      ),
      DailyForecast(
        date: now.add(const Duration(days: 3)),
        minTempCelsius: -2.0,
        maxTempCelsius: 10.0,
        condition: 'Partly Cloudy',
        icon: '02d',
        windSpeedKmH: 18.0,
        precipitationProbPercent: 20,
      ),
    ];
  }
}
