import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../data/mock_nepal.dart';
import '../../../../data/providers/user_treks_providers.dart';
import '../../../../models/trek_model.dart';
import '../../../../theme/app_theme.dart';
import '../../data/location_tracking_service.dart';
import '../providers/tracking_providers.dart';
import '../providers/tracking_ui_providers.dart';
import '../tracking_formatters.dart';
import '../widgets/tracking_widgets.dart';
import 'track_history_screen.dart';
import 'track_session_detail_screen.dart';

/// Live GPS recording (US 3.1), background-safe controls (US 3.2), ETA
/// (US 3.4) and off-route alerting (US 3.5) on top of the existing
/// [trackingNotifierProvider].
class TrackingScreen extends ConsumerStatefulWidget {
  /// Optional trek to preselect, so ETA and off-route alerts are active.
  final Trek? initialTrek;

  const TrackingScreen({super.key, this.initialTrek});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  Trek? _selectedTrek;
  bool _starting = false;
  bool _stopping = false;

  @override
  void initState() {
    super.initState();
    _selectedTrek = widget.initialTrek;
  }

  void _showMessage(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    final trek = _selectedTrek;
    try {
      PlannedTrail? trail;
      if (trek != null) {
        trail = await ref.read(trekTrailProvider(trek.id).future);
      }
      await ref
          .read(trackingNotifierProvider.notifier)
          .startTracking(
            userId: ref.read(userTreksOwnerKeyProvider),
            trekId: trek?.id,
            name: trek?.title ?? 'Recorded trek',
            trailPolyline: trail?.polyline ?? const [],
            remainingElevationGainMeters: trail?.elevationGainMeters ?? 0,
            remainingElevationLossMeters: trail?.elevationLossMeters ?? 0,
          );
      if (trek != null && trail == null) {
        _showMessage(
          'No route data for this trek yet, so ETA and off-route alerts are off. Recording continues.',
        );
      }
    } on LocationTrackingException catch (error) {
      final lower = error.message.toLowerCase();
      if (lower.contains('disabled')) {
        _showMessage(
          error.message,
          actionLabel: 'Location settings',
          onAction: Geolocator.openLocationSettings,
        );
      } else {
        _showMessage(
          error.message,
          actionLabel: 'App settings',
          onAction: Geolocator.openAppSettings,
        );
      }
    } on ArgumentError catch (error) {
      _showMessage('Could not start tracking: ${error.message}');
    } catch (error) {
      _showMessage('Could not start tracking: $error');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _togglePause(TrackingState state) async {
    final notifier = ref.read(trackingNotifierProvider.notifier);
    try {
      if (state.isPaused) {
        await notifier.resumeTracking();
      } else {
        await notifier.pauseTracking();
      }
    } on LocationTrackingException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Something went wrong: $error');
    }
  }

  Future<void> _stop() async {
    if (_stopping) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish this trek?'),
        content: const Text(
          'Recording will stop and the route will be saved to your track history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep recording'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Finish & save'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _stopping = true);
    try {
      final session = await ref
          .read(trackingNotifierProvider.notifier)
          .stopTracking();
      ref.invalidate(trackHistoryProvider);
      if (!mounted) return;
      if (session == null) {
        _showMessage('No GPS points were recorded, so nothing was saved.');
      } else {
        _showMessage('Trek saved to your history.');
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TrackSessionDetailScreen(session: session),
          ),
        );
      }
    } on LocationTrackingException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage("Couldn't save your trek: $error");
    } finally {
      if (mounted) setState(() => _stopping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trackingNotifierProvider);

    // Haptic nudge the moment the user leaves the trail (US 3.5).
    ref.listen<TrackingState>(trackingNotifierProvider, (previous, next) {
      if (previous?.offRouteStatus != true && next.offRouteStatus == true) {
        HapticFeedback.heavyImpact();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trek tracker'),
        actions: [
          IconButton(
            tooltip: 'Track history',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TrackHistoryScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _StatusHeader(state: state),
                const SizedBox(height: AppSpacing.lg),
                if (!state.isTracking) ..._idleSection(),
                if (state.isTracking) ..._recordingSection(state),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _idleSection() {
    final textTheme = Theme.of(context).textTheme;
    return [
      Text('Which trek are you on?', style: textTheme.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      DropdownButtonFormField<String?>(
        value: _selectedTrek?.id,
        isExpanded: true,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.terrain_rounded),
          hintText: 'Free recording (no route)',
        ),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('Free recording (no route)'),
          ),
          for (final trek in MockNepalData.treks)
            DropdownMenuItem<String?>(
              value: trek.id,
              child: Text(trek.title, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: _starting
            ? null
            : (id) => setState(() {
                _selectedTrek = id == null
                    ? null
                    : MockNepalData.treks.firstWhere((t) => t.id == id);
              }),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        _selectedTrek == null
            ? 'Pick a trek to get an ETA and an alert if you leave the trail.'
            : 'ETA and off-route alerts will use this trek\'s trail.',
        style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.xl),
      const TrackingBanner(
        tone: TrackingBannerTone.info,
        icon: Icons.notifications_active_outlined,
        title: 'Keeps recording in the background',
        message: 'While tracking, a notification stays on screen so GPS keeps working when the app is minimised or the screen is off.',
      ),
      const SizedBox(height: AppSpacing.xl),
      FilledButton.icon(
        onPressed: _starting ? null : _start,
        icon: _starting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.play_arrow_rounded),
        label: Text(_starting ? 'Starting GPS…' : 'Start tracking'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
      ),
    ];
  }

  List<Widget> _recordingSection(TrackingState state) {
    final metrics = state.metrics;
    final tiles = <Widget>[
      TrackingMetricTile(
        icon: Icons.timer_outlined,
        label: 'Elapsed time',
        value: TrackingFormatters.duration(metrics.elapsedDuration),
        emphasized: true,
      ),
      TrackingMetricTile(
        icon: Icons.straighten_rounded,
        label: 'Distance',
        value: TrackingFormatters.distance(metrics.distanceMeters),
        emphasized: true,
      ),
      TrackingMetricTile(
        icon: Icons.trending_up_rounded,
        label: 'Elevation gain',
        value: TrackingFormatters.elevation(metrics.elevationGainMeters),
      ),
      TrackingMetricTile(
        icon: Icons.trending_down_rounded,
        label: 'Elevation loss',
        value: TrackingFormatters.elevation(metrics.elevationLossMeters),
      ),
      TrackingMetricTile(
        icon: Icons.speed_rounded,
        label: 'Current speed',
        value: TrackingFormatters.speed(metrics.currentSpeedMps),
      ),
      TrackingMetricTile(
        icon: Icons.directions_walk_rounded,
        label: 'Avg pace',
        value: TrackingFormatters.pace(metrics.averageSpeedMps),
      ),
    ];

    return [
      if (state.offRouteStatus == true) ...[
        const TrackingBanner(
          tone: TrackingBannerTone.warning,
          icon: Icons.wrong_location_outlined,
          title: 'You may be off the trail',
          message: 'Your position is far from the planned route. Check your map and head back to the trail.',
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      if (state.errorMessage != null) ...[
        TrackingBanner(
          tone: TrackingBannerTone.error,
          icon: Icons.gps_off_rounded,
          title: 'GPS problem',
          message: state.errorMessage,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      if (state.points.isEmpty && !state.isPaused) ...[
        const TrackingBanner(
          tone: TrackingBannerTone.info,
          icon: Icons.satellite_alt_rounded,
          title: 'Waiting for a GPS fix…',
          message: 'Move to an open area. Readings appear as soon as the signal is accurate enough.',
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.7,
        children: tiles,
      ),
      const SizedBox(height: AppSpacing.md),
      TrackingMetricTile(
        icon: Icons.flag_rounded,
        label: 'Estimated arrival',
        value: state.eta == null
            ? 'Select a trek for ETA'
            : TrackingFormatters.eta(state.eta!),
      ),
      const SizedBox(height: AppSpacing.xl),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _stopping ? null : () => _togglePause(state),
              icon: Icon(
                state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              ),
              label: Text(state.isPaused ? 'Resume' : 'Pause'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: FilledButton.icon(
              onPressed: _stopping ? null : _stop,
              icon: _stopping
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.stop_rounded),
              label: Text(_stopping ? 'Saving…' : 'Finish'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onPrimary,
                minimumSize: const Size.fromHeight(54),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}

class _StatusHeader extends StatelessWidget {
  final TrackingState state;

  const _StatusHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (String label, IconData icon, Color color) = !state.isTracking
        ? ('Ready to record', Icons.my_location_rounded, AppColors.primary)
        : (state.isPaused
              ? (
                  'Paused',
                  Icons.pause_circle_outline_rounded,
                  AppColors.warning,
                )
              : ('Recording', Icons.radio_button_checked, AppColors.error));
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        if (state.isTracking)
          Text(
            '${state.points.length} GPS points',
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}
