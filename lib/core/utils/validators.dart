import '../constants/app_strings.dart';

/// Pure validator functions used in UI forms and domain models.
abstract class Validators {
  /// Regex pattern for E.164 phone numbers (e.g. +9779812345678)
  static final RegExp _e164Regex = RegExp(r'^\+[1-9][0-9]{6,14}$');

  /// Validates required field: cannot be null or empty.
  static String? validateRequired(String? value, [String fieldName = 'Field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName cannot be empty';
    }
    return null;
  }

  /// Validates full name: required, 2 to 60 characters.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.nameRequired;
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return AppStrings.nameTooShort;
    }
    if (trimmed.length > 60) {
      return AppStrings.nameTooLong;
    }
    return null;
  }

  /// Validates bio: optional, max 300 characters.
  static String? validateBio(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length > 300) {
      return AppStrings.bioTooLong;
    }
    return null;
  }

  /// Validates phone number: optional, must match E.164 format if provided.
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    if (!_e164Regex.hasMatch(trimmed)) {
      return AppStrings.invalidPhoneFormat;
    }
    return null;
  }
}
