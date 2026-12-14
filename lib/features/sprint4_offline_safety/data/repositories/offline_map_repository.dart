import 'dart:async';
import '../../domain/models/offline_region.dart';
import '../../domain/models/safety_poi.dart';
import '../../domain/models/trail_geometry.dart';
import '../datasources/local_offline_cache.dart';
import '../datasources/mapbox_download_service.dart';

abstract class OfflineMapRepository {
  Future<List<OfflineRegion>> getOfflineRegions();
  Stream<OfflineRegion> downloadRegion(OfflineRegion region, double availableStorageMb);
  Future<void> deleteRegion(String regionId);
  Future<List<SafetyPOI>> getPOIsForRegion(String regionId, {SafetyPOIType? filterType});
  Future<TrailGeometry> getTrailGeometry(String trekId, String regionId);
}

class DefaultOfflineMapRepository implements OfflineMapRepository {
  final LocalOfflineCache _cache;
  final MapboxDownloadService _mapboxService;

  DefaultOfflineMapRepository({
    LocalOfflineCache? cache,
    MapboxDownloadService? mapboxService,
  })  : _cache = cache ?? LocalOfflineCache(),
        _mapboxService = mapboxService ?? MapboxDownloadService();

  @override
  Future<List<OfflineRegion>> getOfflineRegions() async {
    final cached = await _cache.getRegions();
    if (cached.isNotEmpty) return cached;

    // Default pre-populated regions for Nepal
    final defaultRegions = [
      const OfflineRegion(
        id: 'annapurna-region',
        name: 'Annapurna Sanctuary & ABC Trail',
        trekId: 'annapurna-base-camp',
        bounds: LatLngBounds(south: 28.2, west: 83.7, north: 28.6, east: 84.0),
        estimatedSizeMb: 42.5,
      ),
      const OfflineRegion(
        id: 'langtang-region',
        name: 'Langtang Valley & Kyanjin Gompa',
        trekId: 'langtang-valley',
        bounds: LatLngBounds(south: 28.1, west: 85.3, north: 28.3, east: 85.6),
        estimatedSizeMb: 28.0,
      ),
      const OfflineRegion(
        id: 'everest-region',
        name: 'Everest Khumbu & EBC Trail',
        trekId: 'everest-base-camp',
        bounds: LatLngBounds(south: 27.6, west: 86.6, north: 28.1, east: 86.9),
        estimatedSizeMb: 56.0,
      ),
      const OfflineRegion(
        id: 'manaslu-region',
        name: 'Manaslu Circuit Trail',
        trekId: 'manaslu-circuit',
        bounds: LatLngBounds(south: 28.3, west: 84.6, north: 28.8, east: 85.1),
        estimatedSizeMb: 35.0,
      ),
    ];

    await _cache.saveRegions(defaultRegions);
    return defaultRegions;
  }

  @override
  Stream<OfflineRegion> downloadRegion(OfflineRegion region, double availableStorageMb) async* {
    final stream = await _mapboxService.startRegionDownload(
      region: region,
      availableStorageMb: availableStorageMb,
    );

    await for (final updatedRegion in stream) {
      if (updatedRegion.isDownloaded) {
        final currentRegions = await getOfflineRegions();
        final updatedList = currentRegions.map((r) => r.id == updatedRegion.id ? updatedRegion : r).toList();
        await _cache.saveRegions(updatedList);
      }
      yield updatedRegion;
    }
  }

  @override
  Future<void> deleteRegion(String regionId) async {
    _mapboxService.cancelDownload(regionId);
    final currentRegions = await getOfflineRegions();
    final updatedList = currentRegions.map((r) {
      if (r.id == regionId) {
        return r.copyWith(
          isDownloaded: false,
          isDownloading: false,
          progress: 0.0,
          downloadedSizeMb: 0.0,
        );
      }
      return r;
    }).toList();

    await _cache.saveRegions(updatedList);
  }

  @override
  Future<List<SafetyPOI>> getPOIsForRegion(String regionId, {SafetyPOIType? filterType}) async {
    final cached = await _cache.getPOIs(regionId);
    List<SafetyPOI> pois = cached;

    if (pois.isEmpty) {
      pois = _generateDefaultPOIsForRegion(regionId);
      await _cache.savePOIs(pois);
    }

    if (filterType != null) {
      return pois.where((p) => p.type == filterType).toList();
    }
    return pois;
  }

  @override
  Future<TrailGeometry> getTrailGeometry(String trekId, String regionId) async {
    final cached = await _cache.getTrailGeometry(trekId);
    if (cached != null) return cached;

    final trail = _generateDefaultTrailGeometry(trekId, regionId);
    await _cache.saveTrailGeometry(trail);
    return trail;
  }

  List<SafetyPOI> _generateDefaultPOIsForRegion(String regionId) {
    if (regionId.contains('annapurna')) {
      return [
        const SafetyPOI(
          id: 'poi-abc-health',
          name: 'Chhomrong First Aid & Health Post',
          type: SafetyPOIType.healthPost,
          latitude: 28.4167,
          longitude: 83.8167,
          altitudeMeters: 2170,
          regionId: 'annapurna-region',
          description: 'Local health post equipped with oxygen cylinders, first aid, and mountain altitude advice.',
          contactPhone: '+977-61-520123',
          operatingHours: '07:00 - 19:00',
          notes: 'Oxygen cylinders and altitude sickness medication available.',
        ),
        const SafetyPOI(
          id: 'poi-abc-helipad',
          name: 'Annapurna Sanctuary Evacuation Helipad',
          type: SafetyPOIType.helipad,
          latitude: 28.5300,
          longitude: 83.8783,
          altitudeMeters: 4130,
          regionId: 'annapurna-region',
          description: 'Emergency rescue helicopter landing pad directly at Annapurna Base Camp.',
          contactPhone: '+977-1-4434222',
          operatingHours: 'Daylight Flying Hours (06:00 - 17:00)',
          notes: 'Requires emergency satellite beacon or phone contact with Pokhara helicopter rescue.',
        ),
        const SafetyPOI(
          id: 'poi-abc-checkpost',
          name: 'Birethanti ACAP & TIMS Checkpost',
          type: SafetyPOIType.checkpost,
          latitude: 28.3167,
          longitude: 83.7833,
          altitudeMeters: 1020,
          regionId: 'annapurna-region',
          description: 'Official permit registration checkpoint for Annapurna Conservation Area Entry.',
          contactPhone: '+977-61-463029',
          operatingHours: '06:00 - 18:00',
          notes: 'Mandatory ACAP permit and TIMS registration card inspection.',
        ),
        const SafetyPOI(
          id: 'poi-mbc-shelter',
          name: 'Machhapuchhre Base Camp Emergency Lodge',
          type: SafetyPOIType.shelter,
          latitude: 28.5000,
          longitude: 83.8500,
          altitudeMeters: 3700,
          regionId: 'annapurna-region',
          description: 'High-altitude teahouse shelter prior to final ABC ascent.',
          contactPhone: '+977-9846012345',
          operatingHours: '24/7 Emergency Shelter',
          notes: 'Warm dining room, blankets, and satellite communications available.',
        ),
      ];
    } else if (regionId.contains('everest')) {
      return [
        const SafetyPOI(
          id: 'poi-ebc-health',
          name: 'HRA Pheriche Altitude Medical Clinic',
          type: SafetyPOIType.healthPost,
          latitude: 27.8933,
          longitude: 86.8189,
          altitudeMeters: 4370,
          regionId: 'everest-region',
          description: 'Himalayan Rescue Association volunteer doctor clinic specializing in AMS and frostbite.',
          contactPhone: '+977-38-540012',
          operatingHours: '08:00 - 18:00 (Emergency 24/7)',
          notes: 'Doctors perform daily AMS lectures and medical checks.',
        ),
        const SafetyPOI(
          id: 'poi-ebc-helipad',
          name: 'Namche Bazaar Emergency Helipad',
          type: SafetyPOIType.helipad,
          latitude: 27.8069,
          longitude: 86.7142,
          altitudeMeters: 3440,
          regionId: 'everest-region',
          description: 'Primary helicopter evacuation hub for Khumbu region.',
          contactPhone: '+977-1-4434222',
          operatingHours: '06:00 - 16:30',
          notes: 'Direct connection to Kathmandu hospitals.',
        ),
        const SafetyPOI(
          id: 'poi-ebc-checkpost',
          name: 'Monjo Sagarmatha National Park Checkpost',
          type: SafetyPOIType.checkpost,
          latitude: 27.7761,
          longitude: 86.7214,
          altitudeMeters: 2835,
          regionId: 'everest-region',
          description: 'National park entry gate and trekker registration point.',
          contactPhone: '+977-38-540123',
          operatingHours: '06:00 - 18:00',
          notes: 'Sagarmatha Park permit and Pasang Lhamu local permit required.',
        ),
      ];
    }

    // Fallback POIs for Langtang or other regions
    return [
      SafetyPOI(
        id: 'poi-$regionId-health',
        name: 'Kyanjin Gompa Health Post',
        type: SafetyPOIType.healthPost,
        latitude: 28.2112,
        longitude: 85.5681,
        altitudeMeters: 3870,
        regionId: regionId,
        description: 'First aid and emergency medical station in Langtang Valley.',
        contactPhone: '+977-10-540055',
        operatingHours: '07:00 - 18:00',
        notes: 'Emergency oxygen and medical kits.',
      ),
      SafetyPOI(
        id: 'poi-$regionId-helipad',
        name: 'Kyanjin Valley Helipad',
        type: SafetyPOIType.helipad,
        latitude: 28.2130,
        longitude: 85.5695,
        altitudeMeters: 3870,
        regionId: regionId,
        description: 'High valley emergency evacuation spot.',
        contactPhone: '+977-1-4434222',
        operatingHours: 'Daylight flying hours',
        notes: 'Equipped with windsock and ground radio.',
      ),
      SafetyPOI(
        id: 'poi-$regionId-checkpost',
        name: 'Dhunche National Park Checkpost',
        type: SafetyPOIType.checkpost,
        latitude: 28.1120,
        longitude: 85.2980,
        altitudeMeters: 1960,
        regionId: regionId,
        description: 'Langtang National Park permit inspection gate.',
        contactPhone: '+977-10-540010',
        operatingHours: '06:00 - 18:00',
        notes: 'TIMS and National Park permit verification.',
      ),
    ];
  }

  TrailGeometry _generateDefaultTrailGeometry(String trekId, String regionId) {
    if (trekId.contains('annapurna') || trekId.contains('mardi')) {
      return TrailGeometry(
        trekId: trekId,
        trekName: 'Annapurna Sanctuary Trail',
        region: 'Annapurna',
        totalDistanceKm: 62.0,
        maxAltitudeMeters: 4130,
        points: const [
          TrailPoint(latitude: 28.3167, longitude: 83.7833, altitudeMeters: 1020, title: 'Nayapul / Birethanti', kilometerMarker: 0.0),
          TrailPoint(latitude: 28.3750, longitude: 83.8120, altitudeMeters: 1940, title: 'Ghandruk', kilometerMarker: 12.5),
          TrailPoint(latitude: 28.4167, longitude: 83.8167, altitudeMeters: 2170, title: 'Chhomrong', kilometerMarker: 24.0),
          TrailPoint(latitude: 28.4620, longitude: 83.8310, altitudeMeters: 2310, title: 'Bamboo', kilometerMarker: 32.0),
          TrailPoint(latitude: 28.4850, longitude: 83.8420, altitudeMeters: 3230, title: 'Deurali', kilometerMarker: 42.0),
          TrailPoint(latitude: 28.5000, longitude: 83.8500, altitudeMeters: 3700, title: 'Machhapuchhre Base Camp', kilometerMarker: 50.0),
          TrailPoint(latitude: 28.5300, longitude: 83.8783, altitudeMeters: 4130, title: 'Annapurna Base Camp', kilometerMarker: 62.0),
        ],
      );
    } else if (trekId.contains('everest') || trekId.contains('ebc')) {
      return TrailGeometry(
        trekId: trekId,
        trekName: 'Everest Base Camp Trail',
        region: 'Everest',
        totalDistanceKm: 130.0,
        maxAltitudeMeters: 5364,
        points: const [
          TrailPoint(latitude: 27.6869, longitude: 86.7292, altitudeMeters: 2860, title: 'Lukla Airport', kilometerMarker: 0.0),
          TrailPoint(latitude: 27.7397, longitude: 86.7131, altitudeMeters: 2610, title: 'Phakding', kilometerMarker: 8.0),
          TrailPoint(latitude: 27.8069, longitude: 86.7142, altitudeMeters: 3440, title: 'Namche Bazaar', kilometerMarker: 19.0),
          TrailPoint(latitude: 27.8358, longitude: 86.7642, altitudeMeters: 3860, title: 'Tengboche', kilometerMarker: 29.5),
          TrailPoint(latitude: 27.8933, longitude: 86.8189, altitudeMeters: 4370, title: 'Pheriche', kilometerMarker: 41.0),
          TrailPoint(latitude: 27.9300, longitude: 86.8280, altitudeMeters: 4940, title: 'Gorak Shep', kilometerMarker: 58.0),
          TrailPoint(latitude: 28.0026, longitude: 86.8528, altitudeMeters: 5364, title: 'Everest Base Camp', kilometerMarker: 65.0),
        ],
      );
    }

    return TrailGeometry(
      trekId: trekId,
      trekName: 'Langtang Valley Trail',
      region: 'Langtang',
      totalDistanceKm: 48.0,
      maxAltitudeMeters: 3870,
      points: const [
        TrailPoint(latitude: 28.1630, longitude: 85.3520, altitudeMeters: 1550, title: 'Syabrubesi', kilometerMarker: 0.0),
        TrailPoint(latitude: 28.1880, longitude: 85.4210, altitudeMeters: 2470, title: 'Lama Hotel', kilometerMarker: 12.0),
        TrailPoint(latitude: 28.2090, longitude: 85.5020, altitudeMeters: 3430, title: 'Langtang Village', kilometerMarker: 28.0),
        TrailPoint(latitude: 28.2112, longitude: 85.5681, altitudeMeters: 3870, title: 'Kyanjin Gompa', kilometerMarker: 38.0),
        TrailPoint(latitude: 28.2320, longitude: 85.5890, altitudeMeters: 4984, title: 'Tsergo Ri Summit', kilometerMarker: 48.0),
      ],
    );
  }
}
