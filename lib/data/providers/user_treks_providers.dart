import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/profile/presentation/providers/profile_providers.dart';
import '../user_treks_repository.dart';

/// Owner key used for saved/planned treks when nobody is signed in through
/// Firebase. Data stored under it lives for the current app session only.
const String guestUserTreksKey = 'guest';

bool _isFirebaseReady() {
  try {
    return Firebase.apps.isNotEmpty;
  } catch (_) {
    return false;
  }
}

/// Firebase uid, or null when Firebase is not initialised / nobody is
/// signed in. Guarded so merely reading it never touches `FirebaseAuth`
/// before `Firebase.initializeApp()` has run.
final _firebaseUidProvider = Provider<String?>((ref) {
  if (!_isFirebaseReady()) return null;
  final uid = ref.watch(currentUserIdProvider);
  return (uid == null || uid.isEmpty) ? null : uid;
});

/// The key saved/planned data is stored under: the Firebase uid when
/// available, otherwise [guestUserTreksKey].
final userTreksOwnerKeyProvider = Provider<String>((ref) {
  return ref.watch(_firebaseUidProvider) ?? guestUserTreksKey;
});

final _guestUserTreksRepositoryProvider =
    Provider<InMemoryUserTreksRepository>((ref) {
  final repo = InMemoryUserTreksRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

/// Firestore-backed when a Firebase user is signed in, otherwise a
/// session-scoped in-memory store with the same contract.
final userTreksRepositoryProvider = Provider<UserTreksRepository>((ref) {
  if (ref.watch(_firebaseUidProvider) == null) {
    return ref.watch(_guestUserTreksRepositoryProvider);
  }
final userTreksRepositoryProvider = Provider<UserTreksRepository>((ref) {
  return FirebaseUserTreksRepository();
});

final savedTrekIdsStreamProvider = StreamProvider<Set<String>>((ref) {
  final key = ref.watch(userTreksOwnerKeyProvider);
  final repo = ref.watch(userTreksRepositoryProvider);
  return repo.watchSavedTrekIds(key);
});

final plannedTrekIdsStreamProvider = StreamProvider<Set<String>>((ref) {
  final key = ref.watch(userTreksOwnerKeyProvider);
  final repo = ref.watch(userTreksRepositoryProvider);
  return repo.watchPlannedTrekIds(key);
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
  final String _uid;

  /// Trek ids with a toggle currently in flight, so a rapid double tap on
  /// the same trek cannot race (read-then-write) against itself.
  final Set<String> _savingIds = {};
  final Set<String> _planningIds = {};
  final String? _uid;

  UserTreksNotifier(this._repository, this._uid)
      : super(const AsyncValue.data(null));

  Future<void> toggleSave(String trekId) =>
      _run(_savingIds, trekId, () => _repository.toggleSaveTrek(_uid, trekId));

  Future<void> togglePlan(String trekId) =>
      _run(_planningIds, trekId, () => _repository.togglePlanTrek(_uid, trekId));

  Future<void> _run(
    Set<String> inFlight,
    String trekId,
    Future<void> Function() action,
  ) async {
    if (_uid.isEmpty || trekId.isEmpty) return;
    if (!inFlight.add(trekId)) return;
    try {
      final result = await AsyncValue.guard(action);
      if (mounted) state = result;
    } finally {
      inFlight.remove(trekId);
    }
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
  final key = ref.watch(userTreksOwnerKeyProvider);
  return UserTreksNotifier(repo, key);
  final uid = ref.watch(currentUserIdProvider);
  return UserTreksNotifier(repo, uid);
});
