import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/models/trek_model.dart';

void main() {
  group('TrekModel & Sub-models Serialization Tests', () {
    test('ItineraryDay fromMap & toMap', () {
      final map = {
        'dayNumber': 1,
        'title': 'Pokhara to Ulleri',
        'altitudeMeters': 1960,
        'walkingHours': '5-6 hrs',
        'accommodation': 'Teahouse',
        'meals': 'BLD',
        'description': 'Climb stone stairs through rhododendron forest.',
        'startPoint': 'Pokhara',
        'endPoint': 'Ulleri',
      };

      final day = ItineraryDay.fromMap(map);
      expect(day.day, 1);
      expect(day.title, 'Pokhara to Ulleri');
      expect(day.maxElevationMeters, 1960);
      expect(day.walkingHours, '5-6 hrs');

      final serialized = day.toMap();
      expect(serialized['title'], 'Pokhara to Ulleri');
      expect(serialized['maxElevationMeters'], 1960);
    });

    test('TrekPermit fromMap & toMap', () {
      final map = {
        'name': 'Annapurna Conservation Area Permit (ACAP)',
        'issuingAuthority': 'NTNC',
        'fee': 'NPR 3,000',
        'feeUsd': '\$30 USD',
        'notes': 'Required at all checkpoints.',
      };

      final permit = TrekPermit.fromMap(map);
      expect(permit.name, contains('ACAP'));
      expect(permit.authority, 'NTNC');
      expect(permit.feeNpr, 'NPR 3,000');

      final serialized = permit.toMap();
      expect(serialized['name'], contains('ACAP'));
    });

    test('Trek fromMap & toMap roundtrip', () {
      final trekMap = {
        'id': 'ebc',
        'title': 'Everest Base Camp Trek',
        'region': 'Everest',
        'difficulty': 'Challenging',
        'durationDays': 12,
        'maxAltitudeMeters': 5364,
        'bestSeasons': ['Spring', 'Autumn'],
        'imageUrl': 'https://example.com/ebc.jpg',
        'overview': 'Classic trek to the foot of Mt. Everest.',
        'searchKeywords': ['everest', 'ebc', 'lukla', 'khumbu'],
        'itinerary': [
          {
            'dayNumber': 1,
            'title': 'Lukla to Phakding',
            'altitudeMeters': 2610,
            'walkingHours': '3-4 hrs',
            'accommodation': 'Teahouse',
            'meals': 'BLD',
            'description': 'Flight to Lukla and trail to Phakding.',
          }
        ],
        'permits': [
          {
            'name': 'Sagarmatha National Park Permit',
            'issuingAuthority': 'Department of National Parks',
            'feeNpr': 'NPR 3,000',
            'feeUsd': '\$30 USD',
            'notes': 'Issued in Monjo.',
          }
        ],
      };

      final trek = Trek.fromMap(trekMap, 'ebc');
      expect(trek.id, 'ebc');
      expect(trek.name, 'Everest Base Camp Trek');
      expect(trek.difficulty, TrekDifficulty.challenging);
      expect(trek.durationDays, 12);
      expect(trek.maxAltitude, 5364);
      expect(trek.seasons, contains('Spring'));
      expect(trek.searchKeywords, contains('khumbu'));
      expect(trek.itinerary.length, 1);
      expect(trek.permits.length, 1);

      final serialized = trek.toMap();
      expect(serialized['id'], 'ebc');
      expect(serialized['title'], 'Everest Base Camp Trek');
      expect(serialized['durationDays'], 12);
    });
  });
}
