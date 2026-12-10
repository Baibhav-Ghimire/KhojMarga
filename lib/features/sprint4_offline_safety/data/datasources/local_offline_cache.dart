import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../domain/models/offline_region.dart';
import '../../domain/models/safety_poi.dart';
import '../../domain/models/trail_geometry.dart';
import '../../domain/models/weather_info.dart';

class LocalOfflineCache {
  static const String _regionsFileName = 'offline_regions.json';
  static const String _poisFileName = 'safety_pois.json';
  static const String _trailsFileName = 'trail_geometries.json';
  static const String _weatherFileName = 'cached_weather.json';

  Future<File> _getFile(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${dir.path}/khojmarga_offline_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return File('${cacheDir.path}/$fileName');
  }

  // --- 1. Offline Regions Cache ---
  Future<List<OfflineRegion>> getRegions() async {
    try {
      final file = await _getFile(_regionsFileName);
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final list = jsonDecode(content) as List? ?? [];
      return list.map((e) => OfflineRegion.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRegions(List<OfflineRegion> regions) async {
    try {
      final file = await _getFile(_regionsFileName);
      final jsonStr = jsonEncode(regions.map((r) => r.toMap()).toList());
      await file.writeAsString(jsonStr);
    } catch (_) {}
  }

  // --- 2. Safety POIs Cache ---
  Future<List<SafetyPOI>> getPOIs(String regionId) async {
    try {
      final file = await _getFile(_poisFileName);
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final list = jsonDecode(content) as List? ?? [];
      final allPOIs = list.map((e) => SafetyPOI.fromMap(e as Map<String, dynamic>)).toList();
      return allPOIs.where((p) => p.regionId.toLowerCase() == regionId.toLowerCase()).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePOIs(List<SafetyPOI> pois) async {
    try {
      final file = await _getFile(_poisFileName);
      List<SafetyPOI> existing = [];
      if (await file.exists()) {
        final content = await file.readAsString();
        final list = jsonDecode(content) as List? ?? [];
        existing = list.map((e) => SafetyPOI.fromMap(e as Map<String, dynamic>)).toList();
      }

      // Merge new POIs by ID
      final Map<String, SafetyPOI> map = {for (var p in existing) p.id: p};
      for (var p in pois) {
        map[p.id] = p;
      }

      final jsonStr = jsonEncode(map.values.map((p) => p.toMap()).toList());
      await file.writeAsString(jsonStr);
    } catch (_) {}
  }

  // --- 3. Trail Geometry Cache ---
  Future<TrailGeometry?> getTrailGeometry(String trekId) async {
    try {
      final file = await _getFile(_trailsFileName);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final map = jsonDecode(content) as Map<String, dynamic>? ?? {};
      if (map.containsKey(trekId)) {
        return TrailGeometry.fromMap(map[trekId] as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTrailGeometry(TrailGeometry trail) async {
    try {
      final file = await _getFile(_trailsFileName);
      Map<String, dynamic> map = {};
      if (await file.exists()) {
        final content = await file.readAsString();
        map = jsonDecode(content) as Map<String, dynamic>? ?? {};
      }
      map[trail.trekId] = trail.toMap();
      await file.writeAsString(jsonEncode(map));
    } catch (_) {}
  }

  // --- 4. Weather Cache ---
  Future<WeatherForecastResponse?> getCachedWeather(String regionName) async {
    try {
      final file = await _getFile(_weatherFileName);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      final map = jsonDecode(content) as Map<String, dynamic>? ?? {};
      final key = regionName.toLowerCase();
      if (map.containsKey(key)) {
        final cachedMap = map[key] as Map<String, dynamic>;
        cachedMap['isCached'] = true;
        if (cachedMap['current'] != null) {
          (cachedMap['current'] as Map<String, dynamic>)['isCached'] = true;
        }
        return WeatherForecastResponse.fromMap(cachedMap);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCachedWeather(WeatherForecastResponse response) async {
    try {
      final file = await _getFile(_weatherFileName);
      Map<String, dynamic> map = {};
      if (await file.exists()) {
        final content = await file.readAsString();
        map = jsonDecode(content) as Map<String, dynamic>? ?? {};
      }
      final key = response.regionName.toLowerCase();
      map[key] = response.toMap();
      await file.writeAsString(jsonEncode(map));
    } catch (_) {}
  }
}
