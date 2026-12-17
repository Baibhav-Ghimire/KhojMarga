import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/data/user_treks_repository.dart';

void main() {
  test(
    'in-memory repository toggles saved and planned treks per owner',
    () async {
      final repository = InMemoryUserTreksRepository();
      addTearDown(repository.dispose);

      expect(await repository.watchSavedTrekIds('guest').first, isEmpty);
      await repository.toggleSaveTrek('guest', 'everest-base-camp');
      expect(await repository.watchSavedTrekIds('guest').first, {
        'everest-base-camp',
      });
      expect(await repository.watchSavedTrekIds('another-user').first, isEmpty);

      await repository.togglePlanTrek('guest', 'annapurna-circuit');
      expect(await repository.watchPlannedTrekIds('guest').first, {
        'annapurna-circuit',
      });

      await repository.toggleSaveTrek('guest', 'everest-base-camp');
      expect(await repository.watchSavedTrekIds('guest').first, isEmpty);
    },
  );
}
