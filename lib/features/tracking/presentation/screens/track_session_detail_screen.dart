import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../theme/app_theme.dart';
import '../../data/gpx_serializer.dart';
import '../../domain/track_point.dart';
import '../../domain/track_session.dart';
import '../tracking_formatters.dart';
import '../widgets/tracking_widgets.dart';

/// Summary of one recorded trek with a route preview and GPX export.
class TrackSessionDetailScreen extends StatelessWidget {
  final TrackSession session;

  const TrackSessionDetailScreen({super.key, required this.session});

  String get _gpx => session.gpxData.isNotEmpty
      ? session.gpxData
      : const GpxSerializer().toGpx(session);

  Future<void> _copyGpx(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _gpx));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('GPX copied to clipboard.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final metrics = session.metrics;
    return Scaffold(
      appBar: AppBar(title: Text(session.name)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  TrackingFormatters.dateTime(session.startedAt),
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AspectRatio(
                  aspectRatio: 1.4,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: session.points.length < 2
                        ? const Center(
                            child: Text(
                              'Not enough GPS points to draw a route.',
                            ),
                          )
                        : Semantics(
                            label: 'Route preview of ${session.name}',
                            child: CustomPaint(
                              painter: RoutePreviewPainter(
                                points: session.points,
                                lineColor: AppColors.primary,
                                startColor: AppColors.success,
                                endColor: AppColors.error,
                              ),
                              size: Size.infinite,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.7,
                  children: [
                    TrackingMetricTile(
                      icon: Icons.straighten_rounded,
                      label: 'Distance',
                      value: TrackingFormatters.distance(
                        metrics.distanceMeters,
                      ),
                      emphasized: true,
                    ),
                    TrackingMetricTile(
                      icon: Icons.timer_outlined,
                      label: 'Total time',
                      value: TrackingFormatters.duration(
                        metrics.elapsedDuration,
                      ),
                      emphasized: true,
                    ),
                    TrackingMetricTile(
                      icon: Icons.trending_up_rounded,
                      label: 'Elevation gain',
                      value: TrackingFormatters.elevation(
                        metrics.elevationGainMeters,
                      ),
                    ),
                    TrackingMetricTile(
                      icon: Icons.trending_down_rounded,
                      label: 'Elevation loss',
                      value: TrackingFormatters.elevation(
                        metrics.elevationLossMeters,
                      ),
                    ),
                    TrackingMetricTile(
                      icon: Icons.directions_walk_rounded,
                      label: 'Moving time',
                      value: TrackingFormatters.duration(
                        metrics.movingDuration,
                      ),
                    ),
                    TrackingMetricTile(
                      icon: Icons.speed_rounded,
                      label: 'Avg speed',
                      value: TrackingFormatters.speed(metrics.averageSpeedMps),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: () => _copyGpx(context),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy GPX route'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a track as a polyline scaled to fit, with start and end markers.
/// Longitude is scaled by cos(latitude) so the shape is not stretched.
class RoutePreviewPainter extends CustomPainter {
  final List<TrackPoint> points;
  final Color lineColor;
  final Color startColor;
  final Color endColor;

  const RoutePreviewPainter({
    required this.points,
    required this.lineColor,
    required this.startColor,
    required this.endColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    var minLat = points.first.latitude, maxLat = points.first.latitude;
    var minLon = points.first.longitude, maxLon = points.first.longitude;
    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLon) minLon = p.longitude;
      if (p.longitude > maxLon) maxLon = p.longitude;
    }
    final midLat = (minLat + maxLat) / 2;
    final lonScale = math.cos(midLat * math.pi / 180);
    final spanX = ((maxLon - minLon) * lonScale).abs();
    final spanY = (maxLat - minLat).abs();
    const padding = 24.0;
    final drawWidth = size.width - padding * 2;
    final drawHeight = size.height - padding * 2;
    final scale = (spanX == 0 && spanY == 0)
        ? 1.0
        : math.min(
            spanX == 0 ? double.infinity : drawWidth / spanX,
            spanY == 0 ? double.infinity : drawHeight / spanY,
          );
    final offsetX = (size.width - spanX * scale) / 2;
    final offsetY = (size.height - spanY * scale) / 2;

    Offset project(TrackPoint p) => Offset(
      offsetX + (p.longitude - minLon) * lonScale * scale,
      size.height - (offsetY + (p.latitude - minLat) * scale),
    );

    final path = Path()
      ..moveTo(project(points.first).dx, project(points.first).dy);
    for (final p in points.skip(1)) {
      final o = project(p);
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(project(points.first), 7, Paint()..color = startColor);
    canvas.drawCircle(project(points.last), 7, Paint()..color = endColor);
  }

  @override
  bool shouldRepaint(RoutePreviewPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.startColor != startColor ||
      oldDelegate.endColor != endColor;
}
