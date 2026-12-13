import '../../../core/utils/validators.dart';

class EmergencyValidator {
  static String? validateBloodGroup(String? value) {
    return Validators.validateRequired(value, 'Blood group');
  }

  static String? validateContactName(String? value) {
    return Validators.validateRequired(value, 'Contact name');
  }

  static String? validateContactPhone(String? value) {
    return Validators.validatePhone(value);
  }
}
