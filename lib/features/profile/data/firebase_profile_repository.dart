import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/user_profile.dart';
import 'profile_repository.dart';

class FirebaseProfileRepository implements ProfileRepository {
  final FirebaseFirestore _firestore;

  FirebaseProfileRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    if (uid.isEmpty) return Stream.value(null);

    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromFirestore(doc);
    }).handleError((error) {
      throw AppFailure.fromException(error);
    });
  }

  @override
  Future<UserProfile?> getProfile(String uid) async {
    if (uid.isEmpty) return null;
    try {
      final doc = await _usersCollection.doc(uid).get();
      if (!doc.exists) return null;
      return UserProfile.fromFirestore(doc);
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }

  @override
  Future<UserProfile> ensureProfileExists({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    try {
      final docRef = _usersCollection.doc(uid);
      final docSnapshot = await docRef.get();

      if (docSnapshot.exists) {
        return UserProfile.fromFirestore(docSnapshot);
      }

      final initialProfile = UserProfile(
        uid: uid,
        email: email,
        fullName: (displayName != null && displayName.trim().isNotEmpty)
            ? displayName.trim()
            : 'Trekker',
      );

      await docRef.set(initialProfile.toInitialMap(), SetOptions(merge: true));

      final newDoc = await docRef.get();
      return UserProfile.fromFirestore(newDoc);
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    try {
      final docRef = _usersCollection.doc(profile.uid);
      await docRef.update(profile.toMap());
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        // If document doesn't exist yet, create it
        await _usersCollection.doc(profile.uid).set(profile.toInitialMap());
      } else {
        throw AppFailure.fromException(e);
      }
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }
}
