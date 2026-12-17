import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/pending_sos_alert.dart';

class PendingSosLocalDataSource {
  Future<Box<dynamic>> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.pendingSosAlertsBoxName)) {
      return Hive.openBox(AppConstants.pendingSosAlertsBoxName);
    }
    return Hive.box(AppConstants.pendingSosAlertsBoxName);
  }

  Future<void> enqueue(PendingSosAlert alert) async {
    final box = await _getBox();
    await box.put(alert.id, alert.toMap());
  }

  Future<List<PendingSosAlert>> fetchPending({String status = 'pending'}) async {
    final box = await _getBox();
    final alerts = box.values
        .whereType<Map>()
        .map(PendingSosAlert.fromMap)
        .where((alert) => alert.status == status)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return alerts;
  }

  Future<void> updateStatus({
    required String id,
    required String status,
    int retryIncrement = 0,
    int maxRetries = 5,
  }) async {
    final box = await _getBox();
    final data = box.get(id);
    if (data is! Map) return;
    var alert = PendingSosAlert.fromMap(data);
    final retryCount = alert.retryCount + retryIncrement;
    final effectiveStatus = status == 'sent'
        ? 'sent'
        : retryCount >= maxRetries
            ? 'failed'
            : status;
    await box.put(id, alert
        .copyWith(retryCount: retryCount, status: effectiveStatus)
        .toMap());
  }

  Future<void> delete(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
}
