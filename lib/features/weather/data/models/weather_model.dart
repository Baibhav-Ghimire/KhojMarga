class ForecastDayModel {
  final String day;
  final double tempMax;
  final double tempMin;
  final String condition;

  ForecastDayModel({
    required this.day,
    required this.tempMax,
    required this.tempMin,
    required this.condition,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'tempMax': tempMax,
        'tempMin': tempMin,
        'condition': condition,
      };

  factory ForecastDayModel.fromJson(Map<String, dynamic> json) => ForecastDayModel(
        day: json['day'] ?? '',
        tempMax: (json['tempMax'] as num?)?.toDouble() ?? 0.0,
        tempMin: (json['tempMin'] as num?)?.toDouble() ?? 0.0,
        condition: json['condition'] ?? '',
      );
}

class WeatherModel {
  final String locationName;
  final double temperature;
  final String condition;
  final int humidity;
  final double windSpeed;
  final double visibility;
  final List<ForecastDayModel> forecast;
  final DateTime lastFetched;

  WeatherModel({
    required this.locationName,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.forecast,
    required this.lastFetched,
  });

  Map<String, dynamic> toJson() => {
        'locationName': locationName,
        'temperature': temperature,
        'condition': condition,
        'humidity': humidity,
        'windSpeed': windSpeed,
        'visibility': visibility,
        'forecast': forecast.map((f) => f.toJson()).toList(),
        'lastFetched': lastFetched.toIso8601String(),
      };

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    var rawForecast = json['forecast'] as List? ?? [];
    List<ForecastDayModel> parsedForecast = rawForecast
        .map((f) => ForecastDayModel.fromJson(Map<String, dynamic>.from(f)))
        .toList();

    return WeatherModel(
      locationName: json['locationName'] ?? 'Namche Bazaar',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 5.0,
      condition: json['condition'] ?? 'Clear',
      humidity: (json['humidity'] as num?)?.toInt() ?? 60,
      windSpeed: (json['windSpeed'] as num?)?.toDouble() ?? 12.0,
      visibility: (json['visibility'] as num?)?.toDouble() ?? 10.0,
      forecast: parsedForecast,
      lastFetched: json['lastFetched'] != null
          ? DateTime.tryParse(json['lastFetched']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  static WeatherModel sampleWeather() {
    return WeatherModel(
      locationName: 'Namche Bazaar (EBC Trail)',
      temperature: 2.5,
      condition: 'Partly Cloudy',
      humidity: 65,
      windSpeed: 18.0,
      visibility: 8.0,
      forecast: [
        ForecastDayModel(day: 'Tomorrow', tempMax: 4.0, tempMin: -2.0, condition: 'Light Snow'),
        ForecastDayModel(day: 'Day 2', tempMax: 1.0, tempMin: -5.0, condition: 'High Wind'),
        ForecastDayModel(day: 'Day 3', tempMax: 6.0, tempMin: -1.0, condition: 'Clear'),
      ],
      lastFetched: DateTime.now(),
    );
  }
}
