class TrackingMetrics {
  final double distanceMeters;
  final double elevationGainMeters;
  final double elevationLossMeters;
  final Duration elapsedDuration;
  final Duration movingDuration;
  final double currentSpeedMps;
  final double averageSpeedMps;

  const TrackingMetrics({
    required this.distanceMeters,
    required this.elevationGainMeters,
    required this.elevationLossMeters,
    required this.elapsedDuration,
    required this.movingDuration,
    required this.currentSpeedMps,
    required this.averageSpeedMps,
  });

  static const zero = TrackingMetrics(
    distanceMeters: 0,
    elevationGainMeters: 0,
    elevationLossMeters: 0,
    elapsedDuration: Duration.zero,
    movingDuration: Duration.zero,
    currentSpeedMps: 0,
    averageSpeedMps: 0,
  );
}
