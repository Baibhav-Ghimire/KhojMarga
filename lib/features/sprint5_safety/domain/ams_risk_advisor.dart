enum LlsSeverity { mild, moderate, severe }
enum AmsRiskLevel { low, moderate, high, severe }

class LakeLouiseScore {
  const LakeLouiseScore({
    required this.headache,
    required this.gastrointestinal,
    required this.fatigue,
    required this.dizziness,
  });

  final int headache;
  final int gastrointestinal;
  final int fatigue;
  final int dizziness;

  int get total => headache + gastrointestinal + fatigue + dizziness;

  LlsSeverity get severity {
    if (total >= 9) return LlsSeverity.severe;
    if (total >= 5) return LlsSeverity.moderate;
    return LlsSeverity.mild;
  }
}

class AmsRiskAdvisor {
  const AmsRiskAdvisor();

  static const normalDailyAscentMeters = 500;

  bool hasExcessiveDailyGain(int metersGained) =>
      metersGained > normalDailyAscentMeters;

  AmsRiskLevel evaluate({
    required LakeLouiseScore score,
    required int dailyElevationGain,
    required double currentAltitude,
  }) {
    final excessive = hasExcessiveDailyGain(dailyElevationGain);
    final highAltitude = currentAltitude >= 3500;
    if (score.severity == LlsSeverity.severe ||
        (score.severity == LlsSeverity.moderate &&
            excessive &&
            highAltitude)) {
      return AmsRiskLevel.severe;
    }
    if (score.severity == LlsSeverity.moderate ||
        (excessive && highAltitude)) {
      return AmsRiskLevel.high;
    }
    if (score.severity == LlsSeverity.mild && (excessive || highAltitude)) {
      return AmsRiskLevel.moderate;
    }
    return AmsRiskLevel.low;
  }

  bool shouldShowWarning(AmsRiskLevel level) =>
      level == AmsRiskLevel.high || level == AmsRiskLevel.severe;
}
