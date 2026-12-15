import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/emergency_info_model.dart';

class EmergencyRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> syncEmergencyInfo(String userId, EmergencyInfo info) async {
    await _firestore
        .collection(AppConstants.emergencyCollection)
        .doc(userId)
        .set(info.toJson(), SetOptions(merge: true));
  }

  Future<EmergencyInfo?> fetchEmergencyInfo(String userId) async {
    final doc = await _firestore
        .collection(AppConstants.emergencyCollection)
        .doc(userId)
        .get();

    if (doc.exists && doc.data() != null) {
      return EmergencyInfo.fromJson(doc.data()!);
    }
    return null;
  }
}
