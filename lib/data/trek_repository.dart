import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trek_model.dart';
import 'mock_nepal.dart';

abstract class TrekRepository {
  Stream<List<Trek>> watchPublishedTreks();
  Future<List<Trek>> getPublishedTreks();
  Future<Trek?> getTrekById(String trekId);
}

class FirebaseTrekRepository implements TrekRepository {
  final FirebaseFirestore _firestore;

  FirebaseTrekRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _treksCollection =>
      _firestore.collection('treks');

  @override
  Stream<List<Trek>> watchPublishedTreks() {
    return _treksCollection
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return MockNepalData.allTreks;
      }
      final list = snapshot.docs
          .map((doc) => Trek.fromFirestore(doc))
          .where((t) => t.isPublished)
          .toList();
      return list.isNotEmpty ? list : MockNepalData.allTreks;
    }).handleError((error) {
      return MockNepalData.allTreks;
    });
  }

  @override
  Future<List<Trek>> getPublishedTreks() async {
    try {
      final snapshot = await _treksCollection.get();
      if (snapshot.docs.isEmpty) {
        return MockNepalData.allTreks;
      }
      final list = snapshot.docs
          .map((doc) => Trek.fromFirestore(doc))
          .where((t) => t.isPublished)
          .toList();
      return list.isNotEmpty ? list : MockNepalData.allTreks;
    } catch (e) {
      return MockNepalData.allTreks;
    }
  }

  @override
  Future<Trek?> getTrekById(String trekId) async {
    try {
      final doc = await _treksCollection.doc(trekId).get();
      if (doc.exists) {
        return Trek.fromFirestore(doc);
      }
      return MockNepalData.allTreks.firstWhere(
        (t) => t.id.toLowerCase() == trekId.toLowerCase(),
        orElse: () => MockNepalData.allTreks.first,
      );
    } catch (e) {
      try {
        return MockNepalData.allTreks.firstWhere(
          (t) => t.id.toLowerCase() == trekId.toLowerCase(),
        );
      } catch (_) {
        return null;
      }
    }
  }
}
