import 'emergency_info.dart';

/// Validation rules for the emergency profile (US 1.5). Each field validator
/// has the `String? Function(String?)` shape a Flutter form expects, and
/// [validateInfo] re-checks the whole object before it is saved.
class EmergencyValidators {
  const EmergencyValidators._();

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  static const int maxContacts = 5;
  static const int maxFreeTextLength = 300;

  static String? contactName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter the contact\'s name';
    if (v.length < 2) return 'Name is too short';
    if (v.length > 60) return 'Name must be 60 characters or fewer';
    return null;
  }

  static String? relationship(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your relationship (e.g. Mother)';
    if (v.length > 30) return 'Keep this to 30 characters or fewer';
    return null;
  }

  /// Accepts an optional leading "+", then 7–15 digits. Spaces, dashes and
  /// brackets are allowed for readability.
  static String? phone(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter a phone number';
    if (!RegExp(r'^\+?[0-9\s\-()]+$').hasMatch(v)) {
      return 'Use digits only, with an optional + at the start';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Phone numbers have 7 to 15 digits';
    }
    return null;
  }

  /// Blood group is optional, but must be a real group when given.
  static String? bloodGroup(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    return bloodGroups.contains(v) ? null : 'Choose a valid blood group';
  }

  static String? Function(String?) freeText(String label) {
    return (value) {
      final v = (value ?? '').trim();
      if (v.length > maxFreeTextLength) {
        return '$label must be $maxFreeTextLength characters or fewer';
      }
      return null;
    };
  }

  /// Optional. Letters, digits, spaces, dashes and slashes; 4–30 characters.
  static String? insuranceNumber(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    if (v.length < 4 || v.length > 30) {
      return 'Insurance number should be 4 to 30 characters';
    }
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9\s\-/]*$').hasMatch(v)) {
      return 'Use letters, numbers, spaces, - or / only';
    }
    return null;
  }

  /// Digits (and a leading +) only, for comparing numbers and dialing.
  static String normalizePhone(String value) {
    final trimmed = value.trim();
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return trimmed.startsWith('+') ? '+$digits' : digits;
  }

  /// Whole-object check run before saving. Returns the first problem found,
  /// or `null` when [info] is valid.
  static String? validateInfo(EmergencyInfo info) {
    final blood = bloodGroup(info.bloodGroup);
    if (blood != null) return blood;
    final allergyError = freeText('Allergies')(info.allergies);
    if (allergyError != null) return allergyError;
    final medicationError = freeText('Medications')(info.medications);
    if (medicationError != null) return medicationError;
    final insurance = insuranceNumber(info.insuranceNumber);
    if (insurance != null) return insurance;

    if (info.contacts.length > maxContacts) {
      return 'You can add up to $maxContacts emergency contacts';
    }
    final seen = <String>{};
    for (final contact in info.contacts) {
      final error =
          contactName(contact.name) ??
          relationship(contact.relationship) ??
          phone(contact.phone);
      if (error != null) return error;
      if (!seen.add(normalizePhone(contact.phone))) {
        return 'Each contact needs a different phone number';
      }
    }
    return null;
  }
}
