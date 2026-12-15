class RiskRuleModel {
  final String triggerType; // 'heavy_rain', 'high_wind', 'hypothermia_temp', 'low_visibility'
  final double threshold;
  final String severity; // 'moderate', 'high', 'extreme'
  final String description;

  RiskRuleModel({
    required this.triggerType,
    required this.threshold,
    required this.severity,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
        'triggerType': triggerType,
        'threshold': threshold,
        'severity': severity,
        'description': description,
      };

  factory RiskRuleModel.fromJson(Map<String, dynamic> json) => RiskRuleModel(
        triggerType: json['triggerType'] ?? '',
        threshold: (json['threshold'] as num?)?.toDouble() ?? 0.0,
        severity: json['severity'] ?? 'moderate',
        description: json['description'] ?? '',
      );

  static List<RiskRuleModel> defaultRules() {
    return [
      RiskRuleModel(
        triggerType: 'high_wind',
        threshold: 25.0,
        severity: 'high',
        description: 'High winds above 25 km/h risk ridge crossings and helicopter grounding.',
      ),
      RiskRuleModel(
        triggerType: 'hypothermia_temp',
        threshold: -5.0,
        severity: 'extreme',
        description: 'Sub-zero temperatures below -5°C increase severe hypothermia risk.',
      ),
      RiskRuleModel(
        triggerType: 'low_visibility',
        threshold: 2.0,
        severity: 'high',
        description: 'Visibility below 2 km causes trail navigation loss.',
      ),
    ];
  }
}
