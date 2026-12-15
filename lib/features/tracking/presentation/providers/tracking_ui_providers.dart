import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers/user_treks_providers.dart';
import '../../../sprint4_offline_safety/presentation/providers/offline_safety_providers.dart';
import '../../domain/track_point.dart';
import '../../domain/track_session.dart';
import '../tracking_formatters.dart';
import 'tracking_providers.dart';

/// The planned route for a trek, prepared for the ETA predictor and the
/// off-route detector (US 3.4 / 3.5).
class PlannedTrail {
  final String trekId;
  final List<TrackPoint> polyline;
  final double elevationGainMeters;
  final double elevationLossMeters;

  const PlannedTrail({
    required this.trekId,
    required this.polyline,
    required this.elevationGainMeters,
    required this.elevationLossMeters,
  });
}

/// Loads the trail geometry that Sprint 4 already provides for a trek and
/// converts it to what the tracking notifier needs. Resolves to `null` when
/// no usable route exists, so callers can fall back to free recording.
final trekTrailProvider = FutureProvider.autoDispose
    .family<PlannedTrail?, String>((ref, trekId) async {
      try {
        final geometry = await ref.watch(trailGeometryProvider(trekId).future);
        final polyline = TrackingFormatters.trailToTrackPoints(
          geometry.points.map(
            (p) => (
              latitude: p.latitude,
              longitude: p.longitude,
              altitude: p.altitudeMeters,
            ),
          ),
        );
        if (polyline.length < 2) return null;
        final change = TrackingFormatters.elevationChange(
          geometry.points.map((p) => p.altitudeMeters),
        );
        return PlannedTrail(
          trekId: trekId,
          polyline: polyline,
          elevationGainMeters: change.gain,
          elevationLossMeters: change.loss,
        );
      } catch (_) {
        return null;
      }
    });

/// The signed-in user's recorded treks, newest first (US 3.3).
final trackHistoryProvider = FutureProvider.autoDispose<List<TrackSession>>((
  ref,
) async {
  final repository = ref.watch(trackingRepositoryProvider);
  final userId = ref.watch(userTreksOwnerKeyProvider);
  return repository.getUserTrackHistory(userId);
});
