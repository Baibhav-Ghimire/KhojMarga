import '../../../../core/connectivity/connectivity_service.dart';
import '../datasources/emergency_local_datasource.dart';
import '../datasources/emergency_remote_datasource.dart';
import '../models/emergency_info_model.dart';

class EmergencyRepository {
  final EmergencyLocalDatasource _localDatasource;
  final EmergencyRemoteDatasource _remoteDatasource;
  final ConnectivityService _connectivityService;
  final String _userId; // e.g. default_user or firebase uid

  EmergencyRepository({
    required EmergencyLocalDatasource localDatasource,
    required EmergencyRemoteDatasource remoteDatasource,
    required ConnectivityService connectivityService,
    String userId = 'default_user',
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _connectivityService = connectivityService,
        _userId = userId;

  Future<EmergencyInfo> getEmergencyInfo() async {
    // 1. Get from local storage first (Instant offline access)
    EmergencyInfo? localInfo = await _localDatasource.getEmergencyInfo();

    final isConnected = await _connectivityService.isConnected();

    if (isConnected) {
      try {
        // Try fetching from remote
        final remoteInfo = await _remoteDatasource.fetchEmergencyInfo(_userId);
        if (remoteInfo != null) {
          // Sync remote data locally with synced = true
          final syncedInfo = remoteInfo.copyWith(isSynced: true);
          await _localDatasource.saveEmergencyInfo(syncedInfo);
          return syncedInfo;
        } else if (localInfo != null && !localInfo.isSynced) {
          // If remote is empty, but we have pending local data, sync up to remote
          await _remoteDatasource.syncEmergencyInfo(_userId, localInfo);
          final newlySynced = localInfo.copyWith(isSynced: true);
          await _localDatasource.saveEmergencyInfo(newlySynced);
          return newlySynced;
        }
      } catch (e) {
        // If remote fails, fallback to local
      }
    }

    if (localInfo == null) {
      localInfo = EmergencyInfo.empty();
      await _localDatasource.saveEmergencyInfo(localInfo);
    }

    return localInfo;
  }

  Future<EmergencyInfo> saveEmergencyInfo(EmergencyInfo info) async {
    final isConnected = await _connectivityService.isConnected();

    bool synced = false;
    if (isConnected) {
      try {
        await _remoteDatasource.syncEmergencyInfo(_userId, info.copyWith(isSynced: true));
        synced = true;
      } catch (e) {
        synced = false;
      }
    }

    final updatedInfo = info.copyWith(
      isSynced: synced,
      lastUpdated: DateTime.now(),
    );

    // Save locally first
    await _localDatasource.saveEmergencyInfo(updatedInfo);
    return updatedInfo;
  }
}
