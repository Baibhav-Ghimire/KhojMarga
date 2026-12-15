import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/firebase/firebase_providers.dart';
import '../../features/profile/presentation/providers/profile_providers.dart';
import '../user_treks_repository.dart';

final userTreksRepositoryProvider = Provider<UserTreksRepository>((ref) {
  return FirebaseUserTreksRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final savedTrekIdsStreamProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || uid.isEmpty) return Stream.value({});
  final repo = ref.watch(userTreksRepositoryProvider);
  return repo.watchSavedTrekIds(uid);
});

final plannedTrekIdsStreamProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || uid.isEmpty) return Stream.value({});
  final repo = ref.watch(userTreksRepositoryProvider);
  return repo.watchPlannedTrekIds(uid);
});

final isTrekSavedProvider = Provider.family<bool, String>((ref, trekId) {
  final savedIdsAsync = ref.watch(savedTrekIdsStreamProvider);
  return savedIdsAsync.value?.contains(trekId) ?? false;
});

final isTrekPlannedProvider = Provider.family<bool, String>((ref, trekId) {
  final plannedIdsAsync = ref.watch(plannedTrekIdsStreamProvider);
  return plannedIdsAsync.value?.contains(trekId) ?? false;
});

class UserTreksNotifier extends StateNotifier<AsyncValue<void>> {
  final UserTreksRepository _repository;
  final String? _uid;

  UserTreksNotifier(this._repository, this._uid)
      : super(const AsyncValue.data(null));

  Future<void> toggleSave(String trekId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.toggleSaveTrek(uid, trekId));
  }

  Future<void> togglePlan(String trekId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.togglePlanTrek(uid, trekId));
  }
}

final userTreksControllerProvider =
    StateNotifierProvider<UserTreksNotifier, AsyncValue<void>>((ref) {
  final repo = ref.watch(userTreksRepositoryProvider);
  final uid = ref.watch(currentUserIdProvider);
  return UserTreksNotifier(repo, uid);
});
