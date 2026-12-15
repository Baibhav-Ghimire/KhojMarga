import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/emergency_info_model.dart';

class EmergencyLocalDatasource {
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.emergencyBoxName)) {
      return await Hive.openBox(AppConstants.emergencyBoxName);
    }
    return Hive.box(AppConstants.emergencyBoxName);
  }

  Future<void> saveEmergencyInfo(EmergencyInfo info) async {
    final box = await _getBox();
    await box.put('current_emergency_info', info.toJson());
  }

  Future<EmergencyInfo?> getEmergencyInfo() async {
    final box = await _getBox();
    final data = box.get('current_emergency_info');
    if (data != null) {
      if (data is Map) {
        final Map<String, dynamic> mapped = Map<String, dynamic>.from(
          data.map((key, value) => MapEntry(key.toString(), value)),
        );
        return EmergencyInfo.fromJson(mapped);
      }
    }
    return null;
  }
}
