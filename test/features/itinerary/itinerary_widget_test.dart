import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khojmarga1/features/itinerary/data/models/itinerary_model.dart';
import 'package:khojmarga1/features/itinerary/presentation/widgets/itinerary_card_widget.dart';

void main() {
  testWidgets('ItineraryCardWidget renders itinerary details correctly', (WidgetTester tester) async {
    final itinerary = Itinerary(
      id: '1',
      title: 'Annapurna Trek',
      destination: 'Pokhara',
      startDate: DateTime(2024, 5, 1),
      endDate: DateTime(2024, 5, 10),
      days: [],
      isSynced: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ItineraryCardWidget(
              itinerary: itinerary,
              onTap: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Annapurna Trek'), findsOneWidget);
    expect(find.text('Pokhara'), findsOneWidget);
  });
}
