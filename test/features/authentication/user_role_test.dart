import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/authentication/domain/user_role.dart';

void main() {
  group('UserRole', () {
    test('has exactly Trekker and Guide', () {
      expect(UserRole.values.length, 2);
      expect(UserRole.trekker.label, 'Trekker');
      expect(UserRole.guide.label, 'Guide');
    });

    test('storage value round-trips through tryParse', () {
      for (final role in UserRole.values) {
        expect(UserRole.tryParse(role.storageValue), role);
      }
    });

    test('tryParse is forgiving about case and spaces', () {
      expect(UserRole.tryParse('  GUIDE '), UserRole.guide);
      expect(UserRole.tryParse('Trekker'), UserRole.trekker);
    });

    test('tryParse returns null for unknown or missing values', () {
      expect(UserRole.tryParse(null), isNull);
      expect(UserRole.tryParse(''), isNull);
      expect(UserRole.tryParse('admin'), isNull);
    });

    test('every role has a description for the selector', () {
      for (final role in UserRole.values) {
        expect(role.description.isNotEmpty, isTrue);
      }
    });
  });
}
