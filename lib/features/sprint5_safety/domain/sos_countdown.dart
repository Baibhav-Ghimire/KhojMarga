enum SosCountdownState { idle, counting, confirmed, cancelled }

class SosCountdown {
  SosCountdown({this.seconds = 5});

  final int seconds;
  int remainingSeconds = 0;
  SosCountdownState state = SosCountdownState.idle;

  void start([int? fromSeconds]) {
    remainingSeconds = fromSeconds ?? seconds;
    state = SosCountdownState.counting;
  }

  void tick() {
    if (state != SosCountdownState.counting) return;
    remainingSeconds--;
    if (remainingSeconds <= 0) {
      remainingSeconds = 0;
      state = SosCountdownState.confirmed;
    }
  }

  void cancel() {
    remainingSeconds = 0;
    state = SosCountdownState.cancelled;
  }

  void reset() {
    remainingSeconds = 0;
    state = SosCountdownState.idle;
  }
}
