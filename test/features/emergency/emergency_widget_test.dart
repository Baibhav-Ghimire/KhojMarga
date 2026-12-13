import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khojmarga1/features/emergency/data/models/emergency_info_model.dart';
import 'package:khojmarga1/features/emergency/presentation/widgets/emergency_card_widget.dart';

void main() {
  testWidgets('EmergencyCardWidget renders info correctly', (WidgetTester tester) async {
    final info = EmergencyInfo(
      bloodGroup: 'B+',
      allergies: ['Penicillin'],
      medications: ['Aspirin'],
      insuranceNumber: 'INS999',
      contacts: [],
      isSynced: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: EmergencyCardWidget(
              emergencyInfo: info,
              onEditPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('B+'), findsOneWidget);
    expect(find.text('Penicillin'), findsOneWidget);
    expect(find.text('Aspirin'), findsOneWidget);
    expect(find.text('INS999'), findsOneWidget);
  });
}
