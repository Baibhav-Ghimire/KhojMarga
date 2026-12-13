import '../../../../core/connectivity/connectivity_service.dart';
import '../datasources/trail_risk_local_datasource.dart';
import '../datasources/trail_risk_remote_datasource.dart';
import '../models/trail_risk_alert_model.dart';

class TrailRiskRepository {
  final TrailRiskLocalDatasource _localDatasource;
  final TrailRiskRemoteDatasource _remoteDatasource;
  final ConnectivityService _connectivityService;

  TrailRiskRepository({
    required TrailRiskLocalDatasource localDatasource,
    required TrailRiskRemoteDatasource remoteDatasource,
    required ConnectivityService connectivityService,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _connectivityService = connectivityService;

  Future<List<TrailRiskAlertModel>> getAlerts() async {
    final localAlerts = await _localDatasource.getAlerts();
    if (await _connectivityService.isConnected()) {
      try {
        final remoteAlerts = await _remoteDatasource.fetchAlerts();
        if (remoteAlerts.isNotEmpty) {
          await _localDatasource.saveAlerts(remoteAlerts);
          return await _localDatasource.getAlerts();
        }
      } catch (_) {}
    }
    return localAlerts;
  }
}
