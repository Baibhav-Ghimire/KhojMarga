import '../domain/track_point.dart';

/// Pure formatting / conversion helpers for the tracking UI (US 3.1 – 3.5).
///
/// Deliberately free of Flutter imports so they can be unit-tested directly.
class TrackingFormatters {
  const TrackingFormatters._();

  /// 0 m -> "0 m", 850 -> "850 m", 12345 -> "12.35 km".
  static String distance(double meters) {
    if (!meters.isFinite || meters < 0) return '0 m';
    if (meters.round() < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(2)} km';
  }

  /// Whole meters with thousands separators, e.g. 1240 -> "1,240 m".
  static String elevation(double meters) {
    final safe = (!meters.isFinite || meters < 0) ? 0 : meters.round();
    return '${_group(safe)} m';
  }

  /// 3723 s -> "1:02:03", 59 s -> "0:59".
  static String duration(Duration value) {
    final total = value.isNegative ? Duration.zero : value;
    final hours = total.inHours;
    final minutes = total.inMinutes.remainder(60);
    final seconds = total.inSeconds.remainder(60);
    String two(int n) => n.toString().padLeft(2, '0');
    if (hours > 0) return '$hours:${two(minutes)}:${two(seconds)}';
    return '$minutes:${two(seconds)}';
  }

  /// Speed in m/s -> "3.6 km/h".
  static String speed(double metersPerSecond) {
    if (!metersPerSecond.isFinite || metersPerSecond < 0) return '0.0 km/h';
    return '${(metersPerSecond * 3.6).toStringAsFixed(1)} km/h';
  }

  /// Pace in min/km, or "--" when not moving.
  static String pace(double metersPerSecond) {
    if (!metersPerSecond.isFinite || metersPerSecond < 0.1) return '--';
    final secondsPerKm = 1000 / metersPerSecond;
    final minutes = secondsPerKm ~/ 60;
    final seconds = (secondsPerKm % 60).round();
    final carry = seconds == 60 ? 1 : 0;
    final shownSeconds = seconds == 60 ? 0 : seconds;
    return '${minutes + carry}:${shownSeconds.toString().padLeft(2, '0')} /km';
  }

  /// ETA as local clock time, adding "(+1d)" when it is on a later day.
  static String eta(DateTime eta, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final local = eta.toLocal();
    final base = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(local.year, local.month, local.day);
    final dayOffset = day.difference(base).inDays;
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    final suffix = dayOffset > 0 ? ' (+${dayOffset}d)' : '';
    return '$hour12:$minute $period$suffix';
  }

  /// "12 Dec 2026, 6:05 AM".
  static String dateTime(DateTime value) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = value.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day} ${months[local.month - 1]} ${local.year}, '
        '$hour12:$minute $period';
  }

  /// Total ascent and descent of an ordered list of altitudes, ignoring
  /// changes smaller than [noiseMeters] to avoid counting GPS jitter.
  static ({double gain, double loss}) elevationChange(
    Iterable<double> altitudes, {
    double noiseMeters = 1.0,
  }) {
    double gain = 0;
    double loss = 0;
    double? previous;
    for (final altitude in altitudes) {
      if (!altitude.isFinite) continue;
      if (previous != null) {
        final delta = altitude - previous;
        if (delta.abs() >= noiseMeters) {
          if (delta > 0) {
            gain += delta;
          } else {
            loss += -delta;
          }
        } else {
          continue; // keep the last accepted altitude as the reference
        }
      }
      previous = altitude;
    }
    return (gain: gain, loss: loss);
  }

  /// Builds [TrackPoint]s from raw (lat, lon, altitude) triples so a trail
  /// can be fed to the off-route detector and ETA predictor. Invalid
  /// coordinates are skipped instead of throwing.
  static List<TrackPoint> trailToTrackPoints(
    Iterable<({double latitude, double longitude, double altitude})> trail, {
    DateTime? timestamp,
  }) {
    final stamp = timestamp ?? DateTime.now();
    final points = <TrackPoint>[];
    for (final p in trail) {
      try {
        points.add(
          TrackPoint(
            latitude: p.latitude,
            longitude: p.longitude,
            elevationMeters: p.altitude.isFinite ? p.altitude : null,
            timestamp: stamp,
          ),
        );
      } on ArgumentError {
        continue;
      }
    }
    return points;
  }

  static String _group(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }
}
