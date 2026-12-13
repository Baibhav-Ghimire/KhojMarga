import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/itinerary_model.dart';

class ItineraryRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Itinerary>> fetchItineraries(String userId) async {
    final snapshot = await _firestore
        .collection(AppConstants.itinerariesCollection)
        .where('userId', isEqualTo: userId) // or user-specific path
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Itinerary.fromJson(data);
    }).toList();
  }

  // Fallback collection structure if needed or root user doc
  Future<List<Itinerary>> fetchUserItineraries(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection(AppConstants.itinerariesCollection)
        .get();

    return snapshot.docs.map((doc) {
      return Itinerary.fromJson(doc.data());
    }).toList();
  }

  Future<void> syncItinerary(String userId, Itinerary itinerary) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection(AppConstants.itinerariesCollection)
        .doc(itinerary.id)
        .set(itinerary.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteItineraryRemote(String userId, String id) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection(AppConstants.itinerariesCollection)
        .doc(id)
        .delete();
  }
}
