import '../../../core/utils/validators.dart';

class ItineraryValidator {
  static String? validateTitle(String? value) {
    return Validators.validateRequired(value, 'Itinerary title');
  }

  static String? validateDestination(String? value) {
    return Validators.validateRequired(value, 'Destination');
  }

  static String? validateDayTitle(String? value) {
    return Validators.validateRequired(value, 'Day title');
  }
}
