import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/poi_model.dart';

class PoiLocalDatasource {
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.poiBoxName)) {
      return await Hive.openBox(AppConstants.poiBoxName);
    }
    return Hive.box(AppConstants.poiBoxName);
  }

  Future<void> savePois(List<PoiModel> pois) async {
    final box = await _getBox();
    for (var poi in pois) {
      await box.put(poi.id, poi.toJson());
    }
  }

  Future<List<PoiModel>> getPois() async {
    final box = await _getBox();
    final List<PoiModel> pois = [];
    for (var key in box.keys) {
      final data = box.get(key);
      if (data != null && data is Map) {
        final Map<String, dynamic> mapped = Map<String, dynamic>.from(
          data.map((k, v) => MapEntry(k.toString(), v)),
        );
        pois.add(PoiModel.fromJson(mapped));
      }
    }
    if (pois.isEmpty) {
      final samples = PoiModel.samplePois();
      await savePois(samples);
      return samples;
    }
    return pois;
  }
}
