// This is a basic Flutter widget test for MargaApp.

import 'package:flutter_test/flutter_test.dart';
import 'package:marga_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('MargaApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MargaApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify that our app launches into RoleSelectionScreen / Marga header.
    expect(find.textContaining('Marga'), findsWidgets);
  });
}
