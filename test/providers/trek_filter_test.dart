import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/data/mock_nepal.dart';
import 'package:khojmarga/data/providers/trek_providers.dart';
import 'package:khojmarga/models/trek_model.dart';

void main() {
  group('Trek Filter Provider Tests', () {
    test('initial state returns all mock treks', () async {
      final container = ProviderContainer(
        overrides: [
          treksStreamProvider.overrideWith((ref) => Stream.value(MockNepalData.allTreks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(treksStreamProvider.future);
      final filtered = container.read(filteredTreksProvider);
      expect(filtered.value?.length, MockNepalData.allTreks.length);
    });

    test('query filter matches title, region, or keywords', () async {
      final container = ProviderContainer(
        overrides: [
          treksStreamProvider.overrideWith((ref) => Stream.value(MockNepalData.allTreks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(treksStreamProvider.future);
      container.read(trekFilterProvider.notifier).setQuery('everest');
      final filtered = container.read(filteredTreksProvider);

      expect(filtered.value, isNotNull);
      expect(filtered.value!.every((t) =>
        t.title.toLowerCase().contains('everest') ||
        t.region.toLowerCase().contains('everest') ||
        t.searchKeywords.any((k) => k.toLowerCase().contains('everest'))
      ), isTrue);
    });

    test('region filter matches exact region', () async {
      final container = ProviderContainer(
        overrides: [
          treksStreamProvider.overrideWith((ref) => Stream.value(MockNepalData.allTreks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(treksStreamProvider.future);
      container.read(trekFilterProvider.notifier).setRegion('Annapurna');
      final filtered = container.read(filteredTreksProvider);

      expect(filtered.value, isNotNull);
      expect(filtered.value!.every((t) => t.region.toLowerCase() == 'annapurna'), isTrue);
    });

    test('duration range filter matches days', () async {
      final container = ProviderContainer(
        overrides: [
          treksStreamProvider.overrideWith((ref) => Stream.value(MockNepalData.allTreks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(treksStreamProvider.future);
      container.read(trekFilterProvider.notifier).setDurationRange(DurationRange.short);
      final filtered = container.read(filteredTreksProvider);

      expect(filtered.value, isNotNull);
      expect(filtered.value!.every((t) => t.durationDays < 7), isTrue);
    });

    test('clearFilters resets all filter state', () async {
      final container = ProviderContainer(
        overrides: [
          treksStreamProvider.overrideWith((ref) => Stream.value(MockNepalData.allTreks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(treksStreamProvider.future);
      container.read(trekFilterProvider.notifier).setRegion('Langtang');
      container.read(trekFilterProvider.notifier).setQuery('Lama');
      expect(container.read(trekFilterProvider).isEmpty, isFalse);

      container.read(trekFilterProvider.notifier).clearFilters();
      expect(container.read(trekFilterProvider).isEmpty, isTrue);
      expect(container.read(filteredTreksProvider).value?.length, MockNepalData.allTreks.length);
    });
  });
}
