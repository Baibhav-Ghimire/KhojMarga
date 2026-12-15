import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/poi_model.dart';

class PoiRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<PoiModel>> fetchPois() async {
    final snapshot = await _firestore.collection(AppConstants.poisCollection).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return PoiModel.fromJson(data);
    }).toList();
  }
}
