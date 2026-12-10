import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/sprint4_offline_safety/presentation/screens/offline_safety_dashboard_screen.dart';

void main() {
  testWidgets('OfflineSafetyDashboardScreen renders map, weather, and region downloader',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OfflineSafetyDashboardScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify Title and Section Headers render
    expect(find.text('Offline Map & Trail Safety'), findsOneWidget);
    expect(find.text('Active Trek Region:'), findsOneWidget);
    expect(find.text('Offline Map Region Manager'), findsOneWidget);
  });
}
