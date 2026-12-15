import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherRemoteDatasource {
  final http.Client client;
  final String apiKey;

  WeatherRemoteDatasource({http.Client? client, this.apiKey = 'demo_key'})
      : client = client ?? http.Client();

  Future<WeatherModel> fetchWeather({double lat = 27.8033, double lng = 86.7131}) async {
    try {
      final url = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lng&units=metric&appid=$apiKey');
      final response = await client.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final main = data['main'] ?? {};
        final wind = data['wind'] ?? {};
        final weatherList = data['weather'] as List? ?? [];
        final condition = weatherList.isNotEmpty ? weatherList[0]['main'] ?? 'Clear' : 'Clear';

        return WeatherModel(
          locationName: data['name'] ?? 'Himalayan Trail',
          temperature: (main['temp'] as num?)?.toDouble() ?? 5.0,
          condition: condition,
          humidity: (main['humidity'] as num?)?.toInt() ?? 50,
          windSpeed: (wind['speed'] as num?)?.toDouble() ?? 10.0,
          visibility: ((data['visibility'] as num?)?.toDouble() ?? 10000) / 1000.0,
          forecast: [
            ForecastDayModel(day: 'Tomorrow', tempMax: 6.0, tempMin: -1.0, condition: 'Clear'),
            ForecastDayModel(day: 'Day 2', tempMax: 2.0, tempMin: -4.0, condition: 'Snow'),
            ForecastDayModel(day: 'Day 3', tempMax: 4.0, tempMin: -2.0, condition: 'Windy'),
          ],
          lastFetched: DateTime.now(),
        );
      }
    } catch (_) {}

    return WeatherModel.sampleWeather();
  }
}
