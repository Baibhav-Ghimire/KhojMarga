import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/check_in_state.dart';

class CheckInRepository {
  Future<Box<dynamic>> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.checkInsBoxName)) {
      return Hive.openBox(AppConstants.checkInsBoxName);
    }
    return Hive.box(AppConstants.checkInsBoxName);
  }

  Future<CheckInState> load() async {
    final box = await _getBox();
    final value = box.get('active');
    return value is Map
        ? CheckInState.fromMap(value)
        : const CheckInState();
  }

  Future<void> save(CheckInState state) async {
    final box = await _getBox();
    await box.put('active', state.toMap());
  }
}
