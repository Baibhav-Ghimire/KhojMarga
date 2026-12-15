import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/itinerary_model.dart';

class ItineraryLocalDatasource {
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.itineraryBoxName)) {
      return await Hive.openBox(AppConstants.itineraryBoxName);
    }
    return Hive.box(AppConstants.itineraryBoxName);
  }

  Future<List<Itinerary>> getItineraries() async {
    final box = await _getBox();
    final List<Itinerary> itineraries = [];
    for (var key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        if (data is Map) {
          final Map<String, dynamic> mapped = Map<String, dynamic>.from(
            data.map((k, v) => MapEntry(k.toString(), v)),
          );
          itineraries.add(Itinerary.fromJson(mapped));
        }
      }
    }
    return itineraries;
  }

  Future<void> saveItinerary(Itinerary itinerary) async {
    final box = await _getBox();
    await box.put(itinerary.id, itinerary.toJson());
  }

  Future<void> deleteItinerary(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  Future<void> saveAllItineraries(List<Itinerary> list) async {
    final box = await _getBox();
    await box.clear();
    for (var item in list) {
      await box.put(item.id, item.toJson());
    }
  }
}
