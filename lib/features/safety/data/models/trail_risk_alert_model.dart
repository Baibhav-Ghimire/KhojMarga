class TrailRiskAlertModel {
  final String id;
  final String regionName;
  final String alertTitle;
  final String severity; // 'low', 'moderate', 'high', 'extreme'
  final String advice;
  final DateTime timestamp;

  TrailRiskAlertModel({
    required this.id,
    required this.regionName,
    required this.alertTitle,
    required this.severity,
    required this.advice,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'regionName': regionName,
        'alertTitle': alertTitle,
        'severity': severity,
        'advice': advice,
        'timestamp': timestamp.toIso8601String(),
      };

  factory TrailRiskAlertModel.fromJson(Map<String, dynamic> json) => TrailRiskAlertModel(
        id: json['id'] ?? '',
        regionName: json['regionName'] ?? '',
        alertTitle: json['alertTitle'] ?? '',
        severity: json['severity'] ?? 'moderate',
        advice: json['advice'] ?? '',
        timestamp: json['timestamp'] != null
            ? DateTime.tryParse(json['timestamp']) ?? DateTime.now()
            : DateTime.now(),
      );

  static List<TrailRiskAlertModel> sampleAlerts() {
    return [
      TrailRiskAlertModel(
        id: 'alert_1',
        regionName: 'Everest Region (High Pass)',
        alertTitle: 'High Wind Warning at Thorong La / Cho La',
        severity: 'high',
        advice: 'Postpone high pass crossings until winds subside below 25 km/h.',
        timestamp: DateTime.now(),
      ),
      TrailRiskAlertModel(
        id: 'alert_2',
        regionName: 'Annapurna Circuit',
        alertTitle: 'Sub-Zero Freezing Alert',
        severity: 'extreme',
        advice: 'Ensure thermal gear and multi-layer insulation are fully prepped.',
        timestamp: DateTime.now(),
      ),
    ];
  }
}
