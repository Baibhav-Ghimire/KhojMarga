enum InactivityPhase { idle, prompted, escalated }

class InactivityController {
  InactivityController({
    this.stationaryThreshold = const Duration(minutes: 30),
    this.promptTimeout = const Duration(minutes: 5),
  });

  final Duration stationaryThreshold;
  final Duration promptTimeout;

  InactivityPhase _phase = InactivityPhase.idle;
  DateTime? _stationarySince;
  DateTime? _promptStartedAt;

  InactivityPhase get phase => _phase;

  void updateLocation({
    required DateTime now,
    required bool isStationary,
  }) {
    if (!isStationary) {
      reset();
      return;
    }
    _stationarySince ??= now;
    if (_phase == InactivityPhase.idle &&
        now.difference(_stationarySince!) >= stationaryThreshold) {
      _phase = InactivityPhase.prompted;
      _promptStartedAt = now;
    }
  }

  bool shouldEscalate(DateTime now) {
    if (_phase != InactivityPhase.prompted || _promptStartedAt == null) {
      return false;
    }
    if (now.difference(_promptStartedAt!) >= promptTimeout) {
      _phase = InactivityPhase.escalated;
      return true;
    }
    return false;
  }

  void confirmOk() => reset();

  void reset() {
    _phase = InactivityPhase.idle;
    _stationarySince = null;
    _promptStartedAt = null;
  }
}
