import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/core/utils/validators.dart';

void main() {
  group('Validators - Name', () {
    test('returns error for null or empty name', () {
      expect(Validators.validateName(null), isNotNull);
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('   '), isNotNull);
    });

    test('returns error for single character name', () {
      expect(Validators.validateName('A'), isNotNull);
    });

    test('returns null (valid) for 2 to 60 characters', () {
      expect(Validators.validateName('Ab'), null);
      expect(Validators.validateName('Aarav Sharma'), null);
      expect(Validators.validateName('a' * 60), null);
    });

    test('returns error for name longer than 60 characters', () {
      expect(Validators.validateName('a' * 61), isNotNull);
    });
  });

  group('Validators - Bio', () {
    test('returns null for empty or null bio', () {
      expect(Validators.validateBio(null), null);
      expect(Validators.validateBio(''), null);
    });

    test('returns null (valid) for bio up to 300 characters', () {
      expect(Validators.validateBio('Trail runner'), null);
      expect(Validators.validateBio('a' * 300), null);
    });

    test('returns error for bio longer than 300 characters', () {
      expect(Validators.validateBio('a' * 301), isNotNull);
    });
  });

  group('Validators - Phone', () {
    test('returns null for empty or null phone (optional field)', () {
      expect(Validators.validatePhone(null), null);
      expect(Validators.validatePhone(''), null);
      expect(Validators.validatePhone('   '), null);
    });

    test('returns null (valid) for valid E.164 phone numbers', () {
      expect(Validators.validatePhone('+9779812345678'), null);
      expect(Validators.validatePhone('+12025550123'), null);
    });

    test('returns error for invalid phone formats', () {
      expect(Validators.validatePhone('9812345678'), isNotNull); // missing +
      expect(Validators.validatePhone('+977 9812345678'), isNotNull); // space not allowed in E.164
      expect(Validators.validatePhone('+abc123456'), isNotNull); // letters
      expect(Validators.validatePhone('+1'), isNotNull); // too short
    });
  });
}
