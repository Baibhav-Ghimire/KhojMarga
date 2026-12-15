import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/datasources/offline_map_local_datasource.dart';
import '../../data/datasources/offline_map_remote_datasource.dart';
import '../../data/models/map_region_model.dart';
import '../../data/repositories/offline_map_repository.dart';

final offlineMapLocalDatasourceProvider = Provider((ref) => OfflineMapLocalDatasource());
final offlineMapRemoteDatasourceProvider = Provider((ref) => OfflineMapRemoteDatasource());

final offlineMapRepositoryProvider = Provider((ref) => OfflineMapRepository(
      localDatasource: ref.read(offlineMapLocalDatasourceProvider),
      remoteDatasource: ref.read(offlineMapRemoteDatasourceProvider),
      connectivityService: ref.read(connectivityServiceProvider),
    ));

final offlineMapProvider = StateNotifierProvider<OfflineMapNotifier, AsyncValue<List<MapRegionModel>>>((ref) {
  return OfflineMapNotifier(ref.read(offlineMapRepositoryProvider));
});

class OfflineMapNotifier extends StateNotifier<AsyncValue<List<MapRegionModel>>> {
  final OfflineMapRepository _repository;

  OfflineMapNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadRegions();
  }

  Future<void> loadRegions() async {
    state = const AsyncValue.loading();
    try {
      final regions = await _repository.getRegions();
      state = AsyncValue.data(regions);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> downloadRegion(String regionId) async {
    try {
      await _repository.downloadRegion(regionId);
      await loadRegions();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteRegionDownload(String regionId) async {
    try {
      await _repository.deleteRegionDownload(regionId);
      await loadRegions();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
