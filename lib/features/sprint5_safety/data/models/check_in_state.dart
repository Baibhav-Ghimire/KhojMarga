class CheckInState {
  const CheckInState({
    this.expectedReturn,
    this.interval,
    this.lastCheckIn,
    this.nextCheckIn,
    this.isActive = false,
    this.isSynced = true,
  });

  final DateTime? expectedReturn;
  final Duration? interval;
  final DateTime? lastCheckIn;
  final DateTime? nextCheckIn;
  final bool isActive;
  final bool isSynced;

  Map<String, dynamic> toMap() => {
        'expectedReturn': expectedReturn?.toIso8601String(),
        'intervalMinutes': interval?.inMinutes,
        'lastCheckIn': lastCheckIn?.toIso8601String(),
        'nextCheckIn': nextCheckIn?.toIso8601String(),
        'isActive': isActive,
        'isSynced': isSynced,
      };

  factory CheckInState.fromMap(Map<dynamic, dynamic> map) {
    DateTime? parse(dynamic value) =>
        value == null ? null : DateTime.tryParse(value.toString());
    final intervalMinutes = (map['intervalMinutes'] as num?)?.toInt();
    return CheckInState(
      expectedReturn: parse(map['expectedReturn']),
      interval:
          intervalMinutes == null ? null : Duration(minutes: intervalMinutes),
      lastCheckIn: parse(map['lastCheckIn']),
      nextCheckIn: parse(map['nextCheckIn']),
      isActive: map['isActive'] == true,
      isSynced: map['isSynced'] != false,
    );
  }

  CheckInState copyWith({
    DateTime? expectedReturn,
    Duration? interval,
    DateTime? lastCheckIn,
    DateTime? nextCheckIn,
    bool? isActive,
    bool? isSynced,
  }) =>
      CheckInState(
        expectedReturn: expectedReturn ?? this.expectedReturn,
        interval: interval ?? this.interval,
        lastCheckIn: lastCheckIn ?? this.lastCheckIn,
        nextCheckIn: nextCheckIn ?? this.nextCheckIn,
        isActive: isActive ?? this.isActive,
        isSynced: isSynced ?? this.isSynced,
      );
}
