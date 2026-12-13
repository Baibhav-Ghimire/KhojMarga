import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/datasources/trail_risk_local_datasource.dart';
import '../../data/datasources/trail_risk_remote_datasource.dart';
import '../../data/models/trail_risk_alert_model.dart';
import '../../data/repositories/trail_risk_repository.dart';

final trailRiskLocalDatasourceProvider = Provider((ref) => TrailRiskLocalDatasource());
final trailRiskRemoteDatasourceProvider = Provider((ref) => TrailRiskRemoteDatasource());

final trailRiskRepositoryProvider = Provider((ref) => TrailRiskRepository(
      localDatasource: ref.read(trailRiskLocalDatasourceProvider),
      remoteDatasource: ref.read(trailRiskRemoteDatasourceProvider),
      connectivityService: ref.read(connectivityServiceProvider),
    ));

final trailRiskProvider = StateNotifierProvider<TrailRiskNotifier, AsyncValue<List<TrailRiskAlertModel>>>((ref) {
  return TrailRiskNotifier(ref.read(trailRiskRepositoryProvider));
});

class TrailRiskNotifier extends StateNotifier<AsyncValue<List<TrailRiskAlertModel>>> {
  final TrailRiskRepository _repository;

  TrailRiskNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    state = const AsyncValue.loading();
    try {
      final alerts = await _repository.getAlerts();
      state = AsyncValue.data(alerts);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
