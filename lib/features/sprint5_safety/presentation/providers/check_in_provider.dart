import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/check_in_state.dart';
import '../../data/repositories/check_in_repository.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../domain/check_in_validator.dart';

final checkInRepositoryProvider =
    Provider<CheckInRepository>((ref) => CheckInRepository());

class CheckInNotifier extends AsyncNotifier<CheckInState> {
  bool _inFlight = false;

  @override
  Future<CheckInState> build() =>
      ref.read(checkInRepositoryProvider).load();

  Future<String?> enable({
    required DateTime expectedReturn,
    required Duration interval,
    required int emergencyContactCount,
  }) async {
    if (_inFlight) return null;
    final returnError =
        CheckInValidator.validateExpectedReturn(expectedReturn, DateTime.now());
    if (returnError != null) return returnError;
    final contactError =
        CheckInValidator.validateEmergencyContacts(emergencyContactCount);
    if (contactError != null) return contactError;

    _inFlight = true;
    state = const AsyncValue.loading();
    final now = DateTime.now();
    final next = now.add(interval);
    final connected =
        await ref.read(connectivityServiceProvider).isConnected();
    final updated = CheckInState(
      expectedReturn: expectedReturn,
      interval: interval,
      lastCheckIn: null,
      nextCheckIn: next,
      isActive: true,
      isSynced: connected,
    );
    await ref.read(checkInRepositoryProvider).save(updated);
    state = AsyncValue.data(updated);
    _inFlight = false;
    return null;
  }

  Future<void> markSafe() async {
    if (_inFlight) return;
    _inFlight = true;
    final current = state.value;
    if (current == null || !current.isActive) {
      _inFlight = false;
      return;
    }
    final now = DateTime.now();
    final interval = current.interval ?? const Duration(hours: 2);
    final connected =
        await ref.read(connectivityServiceProvider).isConnected();
    final updated = current.copyWith(
      lastCheckIn: now,
      nextCheckIn: now.add(interval),
      isSynced: connected,
    );
    await ref.read(checkInRepositoryProvider).save(updated);
    state = AsyncValue.data(updated);
    _inFlight = false;
  }

  Future<void> disable() async {
    if (_inFlight) return;
    _inFlight = true;
    final updated = const CheckInState(isActive: false);
    await ref.read(checkInRepositoryProvider).save(updated);
    state = AsyncValue.data(updated);
    _inFlight = false;
  }
}

final checkInProvider =
    AsyncNotifierProvider<CheckInNotifier, CheckInState>(
  CheckInNotifier.new,
);
