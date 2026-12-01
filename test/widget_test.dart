import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/main.dart';
import 'package:khojmarga/screens/discover_screen.dart';

void main() {
  testWidgets('MargaKhoj app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MargaKhojApp());

    // Verify app opens with discover screen
    expect(find.byType(DiscoverScreen), findsOneWidget);
  });
}
