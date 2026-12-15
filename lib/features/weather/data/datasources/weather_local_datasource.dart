import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/weather_model.dart';

class WeatherLocalDatasource {
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.weatherBoxName)) {
      return await Hive.openBox(AppConstants.weatherBoxName);
    }
    return Hive.box(AppConstants.weatherBoxName);
  }

  Future<void> cacheWeather(WeatherModel weather) async {
    final box = await _getBox();
    await box.put('current_weather', weather.toJson());
  }

  Future<WeatherModel?> getCachedWeather() async {
    final box = await _getBox();
    final data = box.get('current_weather');
    if (data != null && data is Map) {
      final Map<String, dynamic> mapped = Map<String, dynamic>.from(
        data.map((k, v) => MapEntry(k.toString(), v)),
      );
      return WeatherModel.fromJson(mapped);
    }
    return null;
  }
}
