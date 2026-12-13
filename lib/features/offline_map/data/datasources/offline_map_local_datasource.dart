import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/map_region_model.dart';

class OfflineMapLocalDatasource {
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.offlineMapBoxName)) {
      return await Hive.openBox(AppConstants.offlineMapBoxName);
    }
    return Hive.box(AppConstants.offlineMapBoxName);
  }

  Future<void> saveRegions(List<MapRegionModel> regions) async {
    final box = await _getBox();
    for (var region in regions) {
      await box.put(region.id, region.toJson());
    }
  }

  Future<void> saveRegion(MapRegionModel region) async {
    final box = await _getBox();
    await box.put(region.id, region.toJson());
  }

  Future<List<MapRegionModel>> getRegions() async {
    final box = await _getBox();
    final List<MapRegionModel> regions = [];
    for (var key in box.keys) {
      final data = box.get(key);
      if (data != null && data is Map) {
        final Map<String, dynamic> mapped = Map<String, dynamic>.from(
          data.map((k, v) => MapEntry(k.toString(), v)),
        );
        regions.add(MapRegionModel.fromJson(mapped));
      }
    }
    if (regions.isEmpty) {
      final samples = MapRegionModel.sampleRegions();
      await saveRegions(samples);
      return samples;
    }
    return regions;
  }
}
