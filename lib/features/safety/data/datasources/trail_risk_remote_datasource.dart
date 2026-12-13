import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/trail_risk_alert_model.dart';

class TrailRiskRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<TrailRiskAlertModel>> fetchAlerts() async {
    final snapshot = await _firestore.collection(AppConstants.trailRiskAlertsCollection).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return TrailRiskAlertModel.fromJson(data);
    }).toList();
  }
}
