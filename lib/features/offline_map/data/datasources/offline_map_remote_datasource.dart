import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/map_region_model.dart';

class OfflineMapRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<MapRegionModel>> fetchRegions() async {
    final snapshot = await _firestore.collection(AppConstants.mapRegionsCollection).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return MapRegionModel.fromJson(data);
    }).toList();
  }

  Future<void> uploadRegion(MapRegionModel region) async {
    await _firestore
        .collection(AppConstants.mapRegionsCollection)
        .doc(region.id)
        .set(region.toJson(), SetOptions(merge: true));
  }
}
