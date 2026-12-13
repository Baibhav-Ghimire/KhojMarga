import '../../../../core/connectivity/connectivity_service.dart';
import '../datasources/itinerary_local_datasource.dart';
import '../datasources/itinerary_remote_datasource.dart';
import '../models/itinerary_model.dart';

class ItineraryRepository {
  final ItineraryLocalDatasource _localDatasource;
  final ItineraryRemoteDatasource _remoteDatasource;
  final ConnectivityService _connectivityService;
  final String _userId;

  ItineraryRepository({
    required ItineraryLocalDatasource localDatasource,
    required ItineraryRemoteDatasource remoteDatasource,
    required ConnectivityService connectivityService,
    String userId = 'default_user',
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _connectivityService = connectivityService,
        _userId = userId;

  Future<List<Itinerary>> getItineraries() async {
    List<Itinerary> localList = await _localDatasource.getItineraries();
    final isConnected = await _connectivityService.isConnected();

    if (isConnected) {
      try {
        final remoteList = await _remoteDatasource.fetchUserItineraries(_userId);
        if (remoteList.isNotEmpty) {
          // Merge / update local with remote synced data
          await _localDatasource.saveAllItineraries(remoteList);
          return remoteList;
        } else if (localList.isNotEmpty) {
          // Push unsynced local data to remote
          for (var item in localList) {
            await _remoteDatasource.syncItinerary(_userId, item.copyWith(isSynced: true));
          }
          localList = localList.map((e) => e.copyWith(isSynced: true)).toList();
          await _localDatasource.saveAllItineraries(localList);
        }
      } catch (e) {
        // fallback to local if remote fails
      }
    }

    return localList;
  }

  Future<Itinerary> saveItinerary(Itinerary itinerary) async {
    final isConnected = await _connectivityService.isConnected();
    bool synced = false;

    // Ensure days are reindexed before saving
    final reindexedDays = Itinerary.reindexDays(itinerary.days);
    final processed = itinerary.copyWith(
      days: reindexedDays,
      lastUpdated: DateTime.now(),
    );

    if (isConnected) {
      try {
        await _remoteDatasource.syncItinerary(_userId, processed.copyWith(isSynced: true));
        synced = true;
      } catch (e) {
        synced = false;
      }
    }

    final finalItinerary = processed.copyWith(isSynced: synced);
    await _localDatasource.saveItinerary(finalItinerary);
    return finalItinerary;
  }

  Future<void> deleteItinerary(String id) async {
    final isConnected = await _connectivityService.isConnected();
    if (isConnected) {
      try {
        await _remoteDatasource.deleteItineraryRemote(_userId, id);
      } catch (e) {
        // ignore or handle
      }
    }
    await _localDatasource.deleteItinerary(id);
  }
}
