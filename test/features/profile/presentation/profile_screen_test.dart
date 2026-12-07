import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/profile/domain/user_profile.dart';
import 'package:khojmarga/features/profile/presentation/providers/profile_providers.dart';
import 'package:khojmarga/features/profile/presentation/screens/profile_screen.dart';

void main() {
  testWidgets('ProfileScreen renders user profile details', (WidgetTester tester) async {
    const testProfile = UserProfile(
      uid: 'user123',
      email: 'aarav@example.com',
      fullName: 'Aarav Sharma',
      bio: 'Trail runner & mountain trekker',
      phoneNumber: '+9779812345678',
      nationalityCode: 'NP',
      nationalityName: 'Nepal',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('user123'),
          profileStreamProvider.overrideWith((ref) => Stream.value(testProfile)),
        ],
        child: const MaterialApp(
          home: ProfileScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('aarav@example.com'), findsOneWidget);
    expect(find.text('Trail runner & mountain trekker'), findsOneWidget);
    expect(find.text('+9779812345678'), findsOneWidget);
    expect(find.text('🇳🇵 Nepal'), findsOneWidget);
  });
}
