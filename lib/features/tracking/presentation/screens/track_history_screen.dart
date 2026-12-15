import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme.dart';
import '../../../../widgets/trek_states.dart';
import '../../domain/track_session.dart';
import '../providers/tracking_providers.dart';
import '../providers/tracking_ui_providers.dart';
import '../tracking_formatters.dart';
import 'track_session_detail_screen.dart';

/// Saved GPX / route history (US 3.3).
class TrackHistoryScreen extends ConsumerWidget {
  const TrackHistoryScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    TrackSession session,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this trek?'),
        content: Text(
          '"${session.name}" and its recorded route will be removed from your history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(trackingRepositoryProvider).deleteTrackSession(session.id);
      ref.invalidate(trackHistoryProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Trek deleted.')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Couldn't delete: $error")));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(trackHistoryProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Track history')),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => TrekErrorState(
          message: "We couldn't load your recorded treks.",
          onRetry: () => ref.invalidate(trackHistoryProvider),
        ),
        data: (sessions) {
          if (sessions.isEmpty) {
            return const TrekEmptyState(
              icon: Icons.route_outlined,
              title: 'No recorded treks yet',
              subtitle: 'Finish a recording and its route, distance and elevation will be saved here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(trackHistoryProvider),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: sessions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    final metrics = session.metrics;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(AppSpacing.lg),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.route_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(session.name, style: textTheme.titleMedium),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            '${TrackingFormatters.dateTime(session.startedAt)}\n'
                            '${TrackingFormatters.distance(metrics.distanceMeters)} • '
                            '${TrackingFormatters.duration(metrics.elapsedDuration)} • '
                            '▲ ${TrackingFormatters.elevation(metrics.elevationGainMeters)}',
                            style: textTheme.bodySmall,
                          ),
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Delete trek',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _delete(context, ref, session),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                TrackSessionDetailScreen(session: session),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
