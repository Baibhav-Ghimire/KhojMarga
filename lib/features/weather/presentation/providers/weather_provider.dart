import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/datasources/weather_local_datasource.dart';
import '../../data/datasources/weather_remote_datasource.dart';
import '../../data/models/weather_model.dart';
import '../../data/repositories/weather_repository.dart';

final weatherLocalDatasourceProvider = Provider((ref) => WeatherLocalDatasource());
final weatherRemoteDatasourceProvider = Provider((ref) => WeatherRemoteDatasource());

final weatherRepositoryProvider = Provider((ref) => WeatherRepository(
      localDatasource: ref.read(weatherLocalDatasourceProvider),
      remoteDatasource: ref.read(weatherRemoteDatasourceProvider),
      connectivityService: ref.read(connectivityServiceProvider),
    ));

final weatherProvider = StateNotifierProvider<WeatherNotifier, AsyncValue<WeatherModel>>((ref) {
  return WeatherNotifier(ref.read(weatherRepositoryProvider));
});

class WeatherNotifier extends StateNotifier<AsyncValue<WeatherModel>> {
  final WeatherRepository _repository;

  WeatherNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchWeather();
  }

  Future<void> fetchWeather({double lat = 27.8033, double lng = 86.7131}) async {
    state = const AsyncValue.loading();
    try {
      final weather = await _repository.getWeather(lat: lat, lng: lng);
      state = AsyncValue.data(weather);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
