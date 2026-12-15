import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/data/providers/user_treks_providers.dart';
import 'package:khojmarga/data/user_treks_repository.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('InMemoryUserTreksRepository', () {
    test('toggle saves then unsaves and streams each change', () async {
      final repo = InMemoryUserTreksRepository();
      addTearDown(repo.dispose);

      final events = <Set<String>>[];
      final sub = repo.watchSavedTrekIds('u1').listen(events.add);
      addTearDown(sub.cancel);
      await _settle();

      await repo.toggleSaveTrek('u1', 'everest-base-camp');
      await _settle();
      await repo.toggleSaveTrek('u1', 'everest-base-camp');
      await _settle();

      expect(events, [
        <String>{},
        {'everest-base-camp'},
        <String>{},
      ]);
    });

    test('saved and planned lists are independent per user', () async {
      final repo = InMemoryUserTreksRepository();
      addTearDown(repo.dispose);

      await repo.toggleSaveTrek('u1', 'mardi-himal');
      await repo.togglePlanTrek('u1', 'annapurna-circuit');

      expect(await repo.watchSavedTrekIds('u1').first, {'mardi-himal'});
      expect(await repo.watchPlannedTrekIds('u1').first,
          {'annapurna-circuit'});
      expect(await repo.watchSavedTrekIds('u2').first, <String>{});
    });

    test('empty uid or trek id is ignored', () async {
      final repo = InMemoryUserTreksRepository();
      addTearDown(repo.dispose);

      await repo.toggleSaveTrek('', 'mardi-himal');
      await repo.toggleSaveTrek('u1', '');

      expect(await repo.watchSavedTrekIds('u1').first, <String>{});
    });
  });

  group('saved treks providers (no Firebase / guest)', () {
    test('toggleSave updates isTrekSavedProvider and toggles back', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final sub = container.listen(savedTrekIdsStreamProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(savedTrekIdsStreamProvider.future);

      expect(container.read(isTrekSavedProvider('manaslu-circuit')), isFalse);

      final controller = container.read(userTreksControllerProvider.notifier);
      await controller.toggleSave('manaslu-circuit');
      await _settle();
      expect(container.read(isTrekSavedProvider('manaslu-circuit')), isTrue);

      await controller.toggleSave('manaslu-circuit');
      await _settle();
      expect(container.read(isTrekSavedProvider('manaslu-circuit')), isFalse);
    });
  });
}
