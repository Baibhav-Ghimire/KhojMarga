import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/firebase/firebase_providers.dart';
import '../../models/trek_model.dart';
import '../trek_repository.dart';

final trekRepositoryProvider = Provider<TrekRepository>((ref) {
  return FirebaseTrekRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final treksStreamProvider = StreamProvider<List<Trek>>((ref) {
  final repo = ref.watch(trekRepositoryProvider);
  return repo.watchPublishedTreks();
});

class TrekFilterState {
  final String query;
  final String region;
  final String difficulty;
  final DurationRange? durationRange;
  final String season;

  const TrekFilterState({
    this.query = '',
    this.region = 'All',
    this.difficulty = 'All',
    this.durationRange,
    this.season = 'All',
  });

  bool get isEmpty =>
      query.isEmpty &&
      region == 'All' &&
      difficulty == 'All' &&
      durationRange == null &&
      season == 'All';

  int get activeFilterCount {
    int count = 0;
    if (query.isNotEmpty) count++;
    if (region != 'All') count++;
    if (difficulty != 'All') count++;
    if (durationRange != null) count++;
    if (season != 'All') count++;
    return count;
  }

  TrekFilterState copyWith({
    String? query,
    String? region,
    String? difficulty,
    DurationRange? durationRange,
    bool clearDuration = false,
    String? season,
  }) {
    return TrekFilterState(
      query: query ?? this.query,
      region: region ?? this.region,
      difficulty: difficulty ?? this.difficulty,
      durationRange: clearDuration ? null : (durationRange ?? this.durationRange),
      season: season ?? this.season,
    );
  }
}

class TrekFilterNotifier extends StateNotifier<TrekFilterState> {
  TrekFilterNotifier() : super(const TrekFilterState());

  void setQuery(String query) {
    state = state.copyWith(query: query.trim());
  }

  void setRegion(String region) {
    state = state.copyWith(region: region);
  }

  void setDifficulty(String difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void setDurationRange(DurationRange? range) {
    state = state.copyWith(durationRange: range, clearDuration: range == null);
  }

  void setSeason(String season) {
    state = state.copyWith(season: season);
  }

  void clearFilters() {
    state = const TrekFilterState();
  }
}

final trekFilterProvider =
    StateNotifierProvider<TrekFilterNotifier, TrekFilterState>((ref) {
  return TrekFilterNotifier();
});

final filteredTreksProvider = Provider<AsyncValue<List<Trek>>>((ref) {
  final treksAsync = ref.watch(treksStreamProvider);
  final filter = ref.watch(trekFilterProvider);

  return treksAsync.whenData((treks) {
    return treks.where((trek) {
      // 1. Text Query match
      final q = filter.query.toLowerCase();
      final matchesQuery = q.isEmpty ||
          trek.title.toLowerCase().contains(q) ||
          trek.region.toLowerCase().contains(q) ||
          trek.searchKeywords.any((k) => k.toLowerCase().contains(q));

      // 2. Region match
      final matchesRegion =
          filter.region == 'All' || trek.region.toLowerCase() == filter.region.toLowerCase();

      // 3. Difficulty match
      final matchesDifficulty = filter.difficulty == 'All' ||
          trek.difficulty.label.toLowerCase() == filter.difficulty.toLowerCase();

      // 4. Duration match
      final matchesDuration =
          filter.durationRange == null || filter.durationRange!.matches(trek.durationDays);

      // 5. Season match
      final matchesSeason = filter.season == 'All' ||
          trek.bestSeasons.any((s) => s.toLowerCase().contains(filter.season.toLowerCase()));

      return matchesQuery &&
          matchesRegion &&
          matchesDifficulty &&
          matchesDuration &&
          matchesSeason;
    }).toList();
  });
});

final trekByIdProvider =
    FutureProvider.family<Trek?, String>((ref, trekId) async {
  final repo = ref.watch(trekRepositoryProvider);
  return repo.getTrekById(trekId);
});
