import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/profile/domain/user_profile.dart';

void main() {
  group('UserProfile Model Tests', () {
    test('toMap and copyWith round trip', () {
      const profile = UserProfile(
        uid: 'user123',
        email: 'trekker@example.com',
        fullName: 'Aarav Sharma',
        bio: 'Avid mountain hiker',
        phoneNumber: '+9779812345678',
        nationalityCode: 'NP',
        nationalityName: 'Nepal',
        photoUrl: 'https://example.com/avatar.jpg',
        photoPath: 'users/user123/profile/avatar.jpg',
      );

      final map = profile.toMap();
      expect(map['uid'], 'user123');
      expect(map['email'], 'trekker@example.com');
      expect(map['fullName'], 'Aarav Sharma');
      expect(map['bio'], 'Avid mountain hiker');
      expect(map['phoneNumber'], '+9779812345678');
      expect(map['nationalityCode'], 'NP');

      final updated = profile.copyWith(fullName: 'Aarav S.', clearBio: true);
      expect(updated.fullName, 'Aarav S.');
      expect(updated.bio, null);
      expect(updated.phoneNumber, '+9779812345678');
    });

    test('equality test', () {
      const profile1 = UserProfile(
        uid: 'user123',
        email: 'test@example.com',
        fullName: 'Test User',
      );
      const profile2 = UserProfile(
        uid: 'user123',
        email: 'test@example.com',
        fullName: 'Test User',
      );

      expect(profile1, equals(profile2));
    });
  });
}
