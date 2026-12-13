import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga1/features/itinerary/data/models/itinerary_day_model.dart';
import 'package:khojmarga1/features/itinerary/data/models/itinerary_model.dart';

void main() {
  group('Itinerary Model & Day Re-indexing Tests', () {
    test('Automatic dayNumber re-indexing test', () {
      final days = [
        ItineraryDay(dayNumber: 5, title: 'Day A', notes: '', items: []),
        ItineraryDay(dayNumber: 10, title: 'Day B', notes: '', items: []),
        ItineraryDay(dayNumber: 2, title: 'Day C', notes: '', items: []),
      ];

      final reindexed = Itinerary.reindexDays(days);

      expect(reindexed[0].dayNumber, 1);
      expect(reindexed[1].dayNumber, 2);
      expect(reindexed[2].dayNumber, 3);
      expect(reindexed[0].title, 'Day A');
      expect(reindexed[1].title, 'Day B');
      expect(reindexed[2].title, 'Day C');
    });

    test('Itinerary JSON serialization test', () {
      final itinerary = Itinerary(
        id: 'it_1',
        title: 'Everest Base Camp',
        destination: 'Nepal',
        startDate: DateTime(2024, 10, 1),
        endDate: DateTime(2024, 10, 15),
        days: [
          ItineraryDay(dayNumber: 1, title: 'Arrival', notes: 'Welcome', items: []),
        ],
        isSynced: false,
      );

      final json = itinerary.toJson();
      final fromJson = Itinerary.fromJson(json);

      expect(fromJson.id, itinerary.id);
      expect(fromJson.title, itinerary.title);
      expect(fromJson.destination, itinerary.destination);
      expect(fromJson.days.length, 1);
      expect(fromJson.days[0].dayNumber, 1);
    });
  });
}
