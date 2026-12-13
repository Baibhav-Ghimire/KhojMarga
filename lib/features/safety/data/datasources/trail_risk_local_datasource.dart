import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/trail_risk_alert_model.dart';

class TrailRiskLocalDatasource {
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.trailRiskBoxName)) {
      return await Hive.openBox(AppConstants.trailRiskBoxName);
    }
    return Hive.box(AppConstants.trailRiskBoxName);
  }

  Future<void> saveAlerts(List<TrailRiskAlertModel> alerts) async {
    final box = await _getBox();
    for (var alert in alerts) {
      await box.put(alert.id, alert.toJson());
    }
  }

  Future<List<TrailRiskAlertModel>> getAlerts() async {
    final box = await _getBox();
    final List<TrailRiskAlertModel> alerts = [];
    for (var key in box.keys) {
      final data = box.get(key);
      if (data != null && data is Map) {
        final Map<String, dynamic> mapped = Map<String, dynamic>.from(
          data.map((k, v) => MapEntry(k.toString(), v)),
        );
        alerts.add(TrailRiskAlertModel.fromJson(mapped));
      }
    }
    if (alerts.isEmpty) {
      final samples = TrailRiskAlertModel.sampleAlerts();
      await saveAlerts(samples);
      return samples;
    }
    return alerts;
  }
}
