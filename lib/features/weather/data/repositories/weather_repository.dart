import '../../../../core/connectivity/connectivity_service.dart';
import '../datasources/weather_local_datasource.dart';
import '../datasources/weather_remote_datasource.dart';
import '../models/weather_model.dart';

class WeatherRepository {
  final WeatherLocalDatasource _localDatasource;
  final WeatherRemoteDatasource _remoteDatasource;
  final ConnectivityService _connectivityService;

  WeatherRepository({
    required WeatherLocalDatasource localDatasource,
    required WeatherRemoteDatasource remoteDatasource,
    required ConnectivityService connectivityService,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _connectivityService = connectivityService;

  Future<WeatherModel> getWeather({double lat = 27.8033, double lng = 86.7131}) async {
    final isConnected = await _connectivityService.isConnected();
    if (isConnected) {
      try {
        final remoteWeather = await _remoteDatasource.fetchWeather(lat: lat, lng: lng);
        await _localDatasource.cacheWeather(remoteWeather);
        return remoteWeather;
      } catch (_) {}
    }

    final cached = await _localDatasource.getCachedWeather();
    if (cached != null) {
      return cached;
    }

    return WeatherModel.sampleWeather();
  }
}
