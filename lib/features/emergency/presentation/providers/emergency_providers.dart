import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../data/providers/user_treks_providers.dart';
import '../../data/emergency_info_repository.dart';
import '../../domain/emergency_info.dart';

final emergencyInfoRepositoryProvider = Provider<EmergencyInfoRepository>((
  ref,
) {
  return LocalEmergencyInfoRepository(getApplicationDocumentsDirectory);
});

class EmergencyInfoNotifier extends StateNotifier<AsyncValue<EmergencyInfo>> {
  final EmergencyInfoRepository _repository;
  final String _userId;

  EmergencyInfoNotifier(this._repository, this._userId)
    : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() => _repository.load(_userId));
    if (mounted) state = result;
  }

  /// Saves [info]; throws on validation / storage failure so the edit form
  /// can show the message. On success the new value replaces the state.
  Future<void> save(EmergencyInfo info) async {
    await _repository.save(_userId, info);
    final reloaded = await AsyncValue.guard(() => _repository.load(_userId));
    if (mounted) state = reloaded;
  }
}

final emergencyInfoProvider =
    StateNotifierProvider<EmergencyInfoNotifier, AsyncValue<EmergencyInfo>>((
      ref,
    ) {
      return EmergencyInfoNotifier(
        ref.watch(emergencyInfoRepositoryProvider),
        ref.watch(userTreksOwnerKeyProvider),
      );
    });
