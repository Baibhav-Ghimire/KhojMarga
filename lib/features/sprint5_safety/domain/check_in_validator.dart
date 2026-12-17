class CheckInValidator {
  static String? validateExpectedReturn(DateTime? value, DateTime now) {
    if (value == null) return 'Select an expected return date and time.';
    if (!value.isAfter(now)) {
      return 'Expected return must be in the future.';
    }
    return null;
  }

  static String? validateEmergencyContacts(int count) {
    if (count == 0) {
      return 'Add at least one emergency contact before enabling check-ins.';
    }
    return null;
  }
}
