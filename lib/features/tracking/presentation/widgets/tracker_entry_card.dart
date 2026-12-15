import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme.dart';
import '../providers/tracking_providers.dart';
import '../screens/tracking_screen.dart';

/// Entry card shown on the Plan tab. Reflects whether a recording is live.
class TrackerEntryCard extends ConsumerWidget {
  const TrackerEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final isTracking = ref.watch(
      trackingNotifierProvider.select((state) => state.isTracking),
    );
    final isPaused = ref.watch(
      trackingNotifierProvider.select((state) => state.isPaused),
    );
    final title = !isTracking
        ? 'Record a trek'
        : (isPaused ? 'Recording paused' : 'Recording in progress');
    final subtitle = !isTracking
        ? 'Track distance, elevation, ETA and off-route alerts with GPS.'
        : 'Tap to see live distance, elevation and ETA.';

    return Card(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      color: isTracking ? AppColors.primaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isTracking ? Icons.radio_button_checked : Icons.my_location_rounded,
            color: AppColors.onPrimary,
          ),
        ),
        title: Text(title, style: textTheme.titleMedium),
        subtitle: Text(subtitle, style: textTheme.bodySmall),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const TrackingScreen())),
      ),
    );
  }
}
