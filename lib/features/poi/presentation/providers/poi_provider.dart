import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/datasources/poi_local_datasource.dart';
import '../../data/datasources/poi_remote_datasource.dart';
import '../../data/models/poi_model.dart';
import '../../data/repositories/poi_repository.dart';

final poiLocalDatasourceProvider = Provider((ref) => PoiLocalDatasource());
final poiRemoteDatasourceProvider = Provider((ref) => PoiRemoteDatasource());

final poiRepositoryProvider = Provider((ref) => PoiRepository(
      localDatasource: ref.read(poiLocalDatasourceProvider),
      remoteDatasource: ref.read(poiRemoteDatasourceProvider),
      connectivityService: ref.read(connectivityServiceProvider),
    ));

final poiProvider = StateNotifierProvider<PoiNotifier, AsyncValue<List<PoiModel>>>((ref) {
  return PoiNotifier(ref.read(poiRepositoryProvider));
});

class PoiNotifier extends StateNotifier<AsyncValue<List<PoiModel>>> {
  final PoiRepository _repository;

  PoiNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadPois();
  }

  Future<void> loadPois() async {
    state = const AsyncValue.loading();
    try {
      final pois = await _repository.getPois();
      state = AsyncValue.data(pois);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
