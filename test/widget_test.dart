import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/main.dart';
import 'package:khojmarga/features/authentication/screens/login_screen.dart';

void main() {
  testWidgets('MargaKhoj app smoke test', (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(child: MargaKhojApp()),
    );

    // Verify the app opens with the login screen.
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}

