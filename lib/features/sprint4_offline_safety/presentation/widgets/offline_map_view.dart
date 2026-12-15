import 'package:flutter/material.dart';

import '../../domain/models/safety_poi.dart';
import '../../domain/models/trail_geometry.dart';
import 'poi_detail_sheet.dart';

class OfflineMapView extends StatefulWidget {
  final TrailGeometry trail;
  final List<SafetyPOI> pois;
  final SafetyPOIType? activeFilter;
  final ValueChanged<SafetyPOIType?>? onFilterChanged;

  const OfflineMapView({
    super.key,
    required this.trail,
    required this.pois,
    this.activeFilter,
    this.onFilterChanged,
  });

  @override
  State<OfflineMapView> createState() => _OfflineMapViewState();
}

class _OfflineMapViewState extends State<OfflineMapView> {
  double _zoomLevel = 1.0;
  SafetyPOI? _selectedPOI;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredPOIs = widget.activeFilter == null
        ? widget.pois
        : widget.pois.where((p) => p.type == widget.activeFilter).toList();

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        height: 320,
        decoration: BoxDecoration(
          color: Colors.lightGreen.shade50,
        ),
        child: Stack(
          children: [
            // Simulated Vector/Raster Map Canvas with Contours & Trails
            CustomPaint(
              size: Size.infinite,
              painter: _MapCanvasPainter(
                trail: widget.trail,
                pois: filteredPOIs,
                zoomLevel: _zoomLevel,
                theme: theme,
              ),
            ),

            // Top Status Bar Overlay
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.map, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          'OFFLINE VECTOR MAP • ${widget.trail.region}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Max ${widget.trail.maxAltitudeMeters}m',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // POI Marker Tap Buttons
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: filteredPOIs.map((poi) {
                      // Map geographic lat/lng to widget screen coordinates
                      final pos = _latLngToScreen(
                        poi.latitude,
                        poi.longitude,
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );

                      return Positioned(
                        left: pos.dx - 18,
                        top: pos.dy - 18,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedPOI = poi);
                            POIDetailSheet.show(context, poi);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _selectedPOI?.id == poi.id
                                  ? Colors.amber
                                  : Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 4)
                              ],
                            ),
                            child: Text(
                              poi.type.icon,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),

            // Map Controls (Zoom In/Out)
            Positioned(
              bottom: 12,
              right: 12,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'zoomIn',
                    onPressed: () {
                      setState(() => _zoomLevel = (_zoomLevel + 0.2).clamp(0.8, 2.0));
                    },
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 6),
                  FloatingActionButton.small(
                    heroTag: 'zoomOut',
                    onPressed: () {
                      setState(() => _zoomLevel = (_zoomLevel - 0.2).clamp(0.8, 2.0));
                    },
                    child: const Icon(Icons.remove),
                  ),
                ],
              ),
            ),

            // POI Filter Bar
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _FilterChipItem(
                      label: 'All POIs',
                      isSelected: widget.activeFilter == null,
                      onTap: () => widget.onFilterChanged?.call(null),
                    ),
                    const SizedBox(width: 4),
                    _FilterChipItem(
                      label: '🏥 Clinic',
                      isSelected: widget.activeFilter == SafetyPOIType.healthPost,
                      onTap: () => widget.onFilterChanged?.call(SafetyPOIType.healthPost),
                    ),
                    const SizedBox(width: 4),
                    _FilterChipItem(
                      label: '🚁 Helipad',
                      isSelected: widget.activeFilter == SafetyPOIType.helipad,
                      onTap: () => widget.onFilterChanged?.call(SafetyPOIType.helipad),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Offset _latLngToScreen(double lat, double lng, double width, double height) {
    if (widget.trail.points.isEmpty) return Offset(width / 2, height / 2);

    double minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
    for (final p in widget.trail.points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    // Include POI lat/lng in bounds
    for (final p in widget.pois) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final latRange = (maxLat - minLat).abs() < 0.001 ? 0.1 : (maxLat - minLat);
    final lngRange = (maxLng - minLng).abs() < 0.001 ? 0.1 : (maxLng - minLng);

    final x = (lng - minLng) / lngRange * (width - 80) + 40;
    final y = (maxLat - lat) / latRange * (height - 80) + 40;

    return Offset(x * _zoomLevel, y * _zoomLevel);
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green.shade700 : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}

class _MapCanvasPainter extends CustomPainter {
  final TrailGeometry trail;
  final List<SafetyPOI> pois;
  final double zoomLevel;
  final ThemeData theme;

  _MapCanvasPainter({
    required this.trail,
    required this.pois,
    required this.zoomLevel,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (trail.points.isEmpty) return;

    // Draw Topographic Background Grid
    final gridPaint = Paint()
      ..color = Colors.green.shade100.withValues(alpha: 0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (double i = 0; i < size.width; i += 30 * zoomLevel) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double j = 0; j < size.height; j += 30 * zoomLevel) {
      canvas.drawLine(Offset(0, j), Offset(size.width, j), gridPaint);
    }

    // Draw Elevation Contour Lines
    final contourPaint = Paint()
      ..color = Colors.brown.shade200.withValues(alpha: 0.4)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.3), 80 * zoomLevel, contourPaint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.3), 50 * zoomLevel, contourPaint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.3), 20 * zoomLevel, contourPaint);

    // Compute bounding box
    double minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
    for (final p in trail.points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    for (final p in pois) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final latRange = (maxLat - minLat).abs() < 0.001 ? 0.1 : (maxLat - minLat);
    final lngRange = (maxLng - minLng).abs() < 0.001 ? 0.1 : (maxLng - minLng);

    Offset toOffset(double lat, double lng) {
      final x = (lng - minLng) / lngRange * (size.width - 80) + 40;
      final y = (maxLat - lat) / latRange * (size.height - 80) + 40;
      return Offset(x * zoomLevel, y * zoomLevel);
    }

    // Draw Offline Trail Polyline
    final trailPaint = Paint()
      ..color = Colors.deepOrange
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    for (int i = 0; i < trail.points.length; i++) {
      final p = trail.points[i];
      final offset = toOffset(p.latitude, p.longitude);
      if (i == 0) {
        path.moveTo(offset.dx, offset.dy);
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }
    canvas.drawPath(path, trailPaint);

    // Draw Trail Waypoints / Milestones
    final pointPaint = Paint()..color = Colors.deepOrange.shade900;
    for (final p in trail.points) {
      final offset = toOffset(p.latitude, p.longitude);
      canvas.drawCircle(offset, 4 * zoomLevel, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapCanvasPainter oldDelegate) {
    return oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.pois != pois ||
        oldDelegate.trail != trail;
  }
}
