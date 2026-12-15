import '../../../../core/connectivity/connectivity_service.dart';
import '../datasources/offline_map_local_datasource.dart';
import '../datasources/offline_map_remote_datasource.dart';
import '../models/map_region_model.dart';

class OfflineMapRepository {
  final OfflineMapLocalDatasource _localDatasource;
  final OfflineMapRemoteDatasource _remoteDatasource;
  final ConnectivityService _connectivityService;

  OfflineMapRepository({
    required OfflineMapLocalDatasource localDatasource,
    required OfflineMapRemoteDatasource remoteDatasource,
    required ConnectivityService connectivityService,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _connectivityService = connectivityService;

  Future<List<MapRegionModel>> getRegions() async {
    List<MapRegionModel> localRegions = await _localDatasource.getRegions();
    if (await _connectivityService.isConnected()) {
      try {
        final remoteRegions = await _remoteDatasource.fetchRegions();
        if (remoteRegions.isNotEmpty) {
          await _localDatasource.saveRegions(remoteRegions);
          return await _localDatasource.getRegions();
        }
      } catch (_) {}
    }
    return localRegions;
  }

  Future<MapRegionModel> downloadRegion(String regionId) async {
    final regions = await _localDatasource.getRegions();
    final index = regions.indexWhere((r) => r.id == regionId);
    if (index != -1) {
      final updated = regions[index].copyWith(
        isDownloaded: true,
        lastDownloaded: DateTime.now(),
      );
      await _localDatasource.saveRegion(updated);
      if (await _connectivityService.isConnected()) {
        try {
          await _remoteDatasource.uploadRegion(updated);
        } catch (_) {}
      }
      return updated;
    }
    throw Exception('Region not found');
  }

  Future<MapRegionModel> deleteRegionDownload(String regionId) async {
    final regions = await _localDatasource.getRegions();
    final index = regions.indexWhere((r) => r.id == regionId);
    if (index != -1) {
      final updated = regions[index].copyWith(
        isDownloaded: false,
        lastDownloaded: null,
      );
      await _localDatasource.saveRegion(updated);
      return updated;
    }
    throw Exception('Region not found');
  }
}
