import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/datasources/itinerary_local_datasource.dart';
import '../../data/datasources/itinerary_remote_datasource.dart';
import '../../data/models/itinerary_model.dart';
import '../../data/repositories/itinerary_repository.dart';

final itineraryLocalDatasourceProvider = Provider((ref) => ItineraryLocalDatasource());
final itineraryRemoteDatasourceProvider = Provider((ref) => ItineraryRemoteDatasource());

final itineraryRepositoryProvider = Provider((ref) {
  return ItineraryRepository(
    localDatasource: ref.watch(itineraryLocalDatasourceProvider),
    remoteDatasource: ref.watch(itineraryRemoteDatasourceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
  );
});

final itinerariesProvider = StateNotifierProvider<ItineraryNotifier, AsyncValue<List<Itinerary>>>((ref) {
  return ItineraryNotifier(ref.watch(itineraryRepositoryProvider));
});

class ItineraryNotifier extends StateNotifier<AsyncValue<List<Itinerary>>> {
  final ItineraryRepository _repository;

  ItineraryNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadItineraries();
  }

  Future<void> loadItineraries() async {
    state = const AsyncValue.loading();
    try {
      final list = await _repository.getItineraries();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> saveItinerary(Itinerary itinerary) async {
    try {
      await _repository.saveItinerary(itinerary);
      await loadItineraries();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteItinerary(String id) async {
    try {
      await _repository.deleteItinerary(id);
      await loadItineraries();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
