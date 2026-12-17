class PendingSosAlert {
  PendingSosAlert({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.altitude,
    this.retryCount = 0,
    this.status = 'pending',
    Map<String, dynamic>? payload,
  }) : payload = payload ?? const {};

  final String id;
  final String userId;
  final double latitude;
  final double longitude;
  final double? altitude;
  final DateTime timestamp;
  final int retryCount;
  final String status;
  final Map<String, dynamic> payload;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'latitude': latitude,
        'longitude': longitude,
        'altitude': altitude,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'retryCount': retryCount,
        'status': status,
        'payload': payload,
      };

  factory PendingSosAlert.fromMap(Map<dynamic, dynamic> map) {
    final timestampValue = map['timestamp'];
    return PendingSosAlert(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      altitude: (map['altitude'] as num?)?.toDouble(),
      timestamp: timestampValue is DateTime
          ? timestampValue
          : DateTime.tryParse(timestampValue?.toString() ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      retryCount: (map['retryCount'] as num?)?.toInt() ?? 0,
      status: map['status']?.toString() ?? 'pending',
      payload: Map<String, dynamic>.from(map['payload'] as Map? ?? const {}),
    );
  }

  PendingSosAlert copyWith({
    int? retryCount,
    String? status,
  }) =>
      PendingSosAlert(
        id: id,
        userId: userId,
        latitude: latitude,
        longitude: longitude,
        altitude: altitude,
        timestamp: timestamp,
        retryCount: retryCount ?? this.retryCount,
        status: status ?? this.status,
        payload: payload,
      );
}
