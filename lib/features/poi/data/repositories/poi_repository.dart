import '../../../../core/connectivity/connectivity_service.dart';
import '../datasources/poi_local_datasource.dart';
import '../datasources/poi_remote_datasource.dart';
import '../models/poi_model.dart';

class PoiRepository {
  final PoiLocalDatasource _localDatasource;
  final PoiRemoteDatasource _remoteDatasource;
  final ConnectivityService _connectivityService;

  PoiRepository({
    required PoiLocalDatasource localDatasource,
    required PoiRemoteDatasource remoteDatasource,
    required ConnectivityService connectivityService,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _connectivityService = connectivityService;

  Future<List<PoiModel>> getPois() async {
    final localPois = await _localDatasource.getPois();
    if (await _connectivityService.isConnected()) {
      try {
        final remotePois = await _remoteDatasource.fetchPois();
        if (remotePois.isNotEmpty) {
          await _localDatasource.savePois(remotePois);
          return await _localDatasource.getPois();
        }
      } catch (_) {}
    }
    return localPois;
  }
}
