import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/errors/app_failure.dart';

abstract class UserTreksRepository {
  Stream<Set<String>> watchSavedTrekIds(String uid);
  Stream<Set<String>> watchPlannedTrekIds(String uid);
  Future<void> toggleSaveTrek(String uid, String trekId);
  Future<void> togglePlanTrek(String uid, String trekId);
}

class FirebaseUserTreksRepository implements UserTreksRepository {
  final FirebaseFirestore _firestore;

  FirebaseUserTreksRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<Set<String>> watchSavedTrekIds(String uid) {
    if (uid.isEmpty) return Stream.value({});

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('saved_treks')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet())
        .handleError((error) {
      throw AppFailure.fromException(error);
    });
  }

  @override
  Stream<Set<String>> watchPlannedTrekIds(String uid) {
    if (uid.isEmpty) return Stream.value({});

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('planned_treks')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet())
        .handleError((error) {
      throw AppFailure.fromException(error);
    });
  }

  @override
  Future<void> toggleSaveTrek(String uid, String trekId) async {
    if (uid.isEmpty) return;
    try {
      final docRef = _firestore
          .collection('users')
          .doc(uid)
          .collection('saved_treks')
          .doc(trekId);

      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.delete();
      } else {
        await docRef.set({
          'savedAt': FieldValue.serverTimestamp(),
          'trekId': trekId,
        });
      }
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }

  @override
  Future<void> togglePlanTrek(String uid, String trekId) async {
    if (uid.isEmpty) return;
    try {
      final docRef = _firestore
          .collection('users')
          .doc(uid)
          .collection('planned_treks')
          .doc(trekId);

      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.delete();
      } else {
        await docRef.set({
          'plannedAt': FieldValue.serverTimestamp(),
          'trekId': trekId,
        });
      }
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }
}
