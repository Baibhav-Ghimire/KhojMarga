import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga1/features/weather/data/models/weather_model.dart';

void main() {
  group('Weather Model & Forecast Tests', () {
    test('WeatherModel JSON serialization test', () {
      final weather = WeatherModel(
        locationName: 'Everest Base Camp',
        temperature: -2.0,
        condition: 'Snow',
        humidity: 70,
        windSpeed: 20.0,
        visibility: 5.0,
        forecast: [
          ForecastDayModel(day: 'Day 1', tempMax: 0.0, tempMin: -10.0, condition: 'Blizzard'),
        ],
        lastFetched: DateTime(2024, 10, 1, 12, 0),
      );

      final json = weather.toJson();
      final fromJson = WeatherModel.fromJson(json);

      expect(fromJson.locationName, 'Everest Base Camp');
      expect(fromJson.temperature, -2.0);
      expect(fromJson.condition, 'Snow');
      expect(fromJson.humidity, 70);
      expect(fromJson.forecast.length, 1);
      expect(fromJson.forecast[0].day, 'Day 1');
      expect(fromJson.forecast[0].condition, 'Blizzard');
    });
  });
}
