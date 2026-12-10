class PaceEtaPrediction {
  final Duration estimatedDuration;
  final DateTime eta;

  const PaceEtaPrediction({required this.estimatedDuration, required this.eta});
}

class PaceEtaPredictor {
  static const double flatPaceMetersPerHour = 5000;
  static const double ascentMetersPerHour = 600;
  static const double descentAdjustmentMetersPerHour = 1200;

  const PaceEtaPredictor();

  PaceEtaPrediction predict({
    required double remainingDistanceMeters,
    required double elevationGainMeters,
    required double elevationLossMeters,
    double userSpeedCorrectionFactor = 1.0,
    DateTime? from,
  }) {
    _validateNonNegativeFinite(
      remainingDistanceMeters,
      'remainingDistanceMeters',
    );
    _validateNonNegativeFinite(elevationGainMeters, 'elevationGainMeters');
    _validateNonNegativeFinite(elevationLossMeters, 'elevationLossMeters');
    if (!userSpeedCorrectionFactor.isFinite || userSpeedCorrectionFactor <= 0) {
      throw ArgumentError.value(
        userSpeedCorrectionFactor,
        'userSpeedCorrectionFactor',
        'Must be finite and greater than zero.',
      );
    }

    final correctionFactor = userSpeedCorrectionFactor.clamp(0.5, 2.0);
    final flatHours = remainingDistanceMeters / flatPaceMetersPerHour;
    final ascentHours = elevationGainMeters / ascentMetersPerHour;
    final descentAdjustmentHours =
        elevationLossMeters / descentAdjustmentMetersPerHour;
    final baselineHours = (flatHours + ascentHours - descentAdjustmentHours)
        .clamp(0.0, double.infinity);
    final duration = Duration(
      microseconds:
          (baselineHours * Duration.microsecondsPerHour / correctionFactor)
              .round(),
    );

    return PaceEtaPrediction(
      estimatedDuration: duration,
      eta: (from ?? DateTime.now()).add(duration),
    );
  }

  void _validateNonNegativeFinite(double value, String name) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(
        value,
        name,
        'Must be finite and non-negative.',
      );
    }
  }
}
