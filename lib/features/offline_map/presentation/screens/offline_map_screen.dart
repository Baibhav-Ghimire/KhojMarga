import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/offline_map_provider.dart';
import '../../data/models/map_region_model.dart';
import '../../../poi/presentation/providers/poi_provider.dart';
import '../../../poi/data/models/poi_model.dart';

class OfflineMapScreen extends ConsumerStatefulWidget {
  const OfflineMapScreen({super.key});

  @override
  ConsumerState<OfflineMapScreen> createState() => _OfflineMapScreenState();
}

class _OfflineMapScreenState extends ConsumerState<OfflineMapScreen> {
  MapRegionModel? _selectedRegion;
  bool _showTrails = true;
  bool _showPois = true;

  @override
  Widget build(BuildContext context) {
    final regionsState = ref.watch(offlineMapProvider);
    final poisState = ref.watch(poiProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Maps & Trails'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(offlineMapProvider.notifier).loadRegions();
              ref.read(poiProvider.notifier).loadPois();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 280,
            width: double.infinity,
            color: Colors.blueGrey[900],
            child: Stack(
              children: [
                Center(
                  child: _selectedRegion == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map, size: 64, color: Colors.white54),
                            SizedBox(height: 8),
                            Text(
                              'Select an Offline Region Below',
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                          ],
                        )
                      : CustomPaint(
                          size: const Size(double.infinity, 280),
                          painter: MapCanvasPainter(
                            region: _selectedRegion!,
                            showTrails: _showTrails,
                            pois: poisState.valueOrNull ?? [],
                            showPois: _showPois,
                          ),
                        ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Trails', style: TextStyle(color: Colors.white, fontSize: 12)),
                            Switch(
                              value: _showTrails,
                              onChanged: (val) => setState(() => _showTrails = val),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('POIs', style: TextStyle(color: Colors.white, fontSize: 12)),
                            Switch(
                              value: _showPois,
                              onChanged: (val) => setState(() => _showPois = val),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_selectedRegion != null)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _selectedRegion!.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Available Offline Regions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: regionsState.when(
              data: (regions) {
                if (_selectedRegion == null && regions.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _selectedRegion = regions.first;
                    });
                  });
                }
                return ListView.builder(
                  itemCount: regions.length,
                  itemBuilder: (context, index) {
                    final region = regions[index];
                    final isSelected = _selectedRegion?.id == region.id;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      color: isSelected ? Colors.teal[50] : null,
                      child: ListTile(
                        onTap: () => setState(() => _selectedRegion = region),
                        title: Text(region.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          'Size: ${region.fileSizeMb} MB • Trails: ${region.trailNames.length}',
                        ),
                        trailing: region.isDownloaded
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => ref
                                        .read(offlineMapProvider.notifier)
                                        .deleteRegionDownload(region.id),
                                    tooltip: 'Remove download',
                                  ),
                                ],
                              )
                            : ElevatedButton.icon(
                                onPressed: () => ref
                                    .read(offlineMapProvider.notifier)
                                    .downloadRegion(region.id),
                                icon: const Icon(Icons.download, size: 16),
                                label: const Text('Download'),
                              ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text('Error loading regions: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class MapCanvasPainter extends CustomPainter {
  final MapRegionModel region;
  final bool showTrails;
  final List<PoiModel> pois;
  final bool showPois;

  MapCanvasPainter({
    required this.region,
    required this.showTrails,
    required this.pois,
    required this.showPois,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintBg = Paint()
      ..color = Colors.blueGrey[800]!
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintBg);

    final gridPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1.0;
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    if (showTrails && region.trailCoordinates.isNotEmpty) {
      final trailPaint = Paint()
        ..color = Colors.amberAccent
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      for (var poly in region.trailCoordinates) {
        if (poly.length < 2) continue;
        final path = Path();
        for (int i = 0; i < poly.length; i++) {
          final pt = poly[i];
          final x = (pt['lng']! - region.minLng) / (region.maxLng - region.minLng == 0 ? 1 : region.maxLng - region.minLng) * size.width;
          final y = size.height - ((pt['lat']! - region.minLat) / (region.maxLat - region.minLat == 0 ? 1 : region.maxLat - region.minLat) * size.height);
          if (i == 0) {
            path.moveTo(x.clamp(10, size.width - 10), y.clamp(10, size.height - 10));
          } else {
            path.lineTo(x.clamp(10, size.width - 10), y.clamp(10, size.height - 10));
          }
        }
        canvas.drawPath(path, trailPaint);
      }
    }

    if (showPois && pois.isNotEmpty) {
      final poiPaint = Paint()..style = PaintingStyle.fill;
      for (var poi in pois) {
        final x = (poi.lng - region.minLng) / (region.maxLng - region.minLng == 0 ? 1 : region.maxLng - region.minLng) * size.width;
        final y = size.height - ((poi.lat - region.minLat) / (region.maxLat - region.minLat == 0 ? 1 : region.maxLat - region.minLat) * size.height);

        if (x >= 0 && x <= size.width && y >= 0 && y <= size.height) {
          if (poi.type == 'health_post') {
            poiPaint.color = Colors.redAccent;
          } else if (poi.type == 'helipad') {
            poiPaint.color = Colors.orangeAccent;
          } else {
            poiPaint.color = Colors.lightBlueAccent;
          }
          canvas.drawCircle(Offset(x, y), 6, poiPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant MapCanvasPainter oldDelegate) {
    return oldDelegate.region.id != region.id ||
        oldDelegate.showTrails != showTrails ||
        oldDelegate.showPois != showPois ||
        oldDelegate.pois.length != pois.length;
  }
}
