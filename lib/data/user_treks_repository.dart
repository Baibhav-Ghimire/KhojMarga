import 'dart:async';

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

/// Session-scoped store used when nobody is signed in through Firebase
/// (for example while Firebase / real auth is not configured yet).
///
/// Implements the same contract as [FirebaseUserTreksRepository], so the UI
/// and providers behave identically. Data lives only for the app session.
class InMemoryUserTreksRepository implements UserTreksRepository {
  final Map<String, Set<String>> _saved = {};
  final Map<String, Set<String>> _planned = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<Set<String>> _watch(Map<String, Set<String>> store, String uid) {
    if (uid.isEmpty) return Stream.value(<String>{});

    Set<String> snapshot() => Set<String>.of(store[uid] ?? const <String>{});

    final controller = StreamController<Set<String>>();
    StreamSubscription<void>? subscription;
    controller.onListen = () {
      controller.add(snapshot());
      subscription = _changes.stream.listen((_) => controller.add(snapshot()));
    };
    controller.onCancel = () => subscription?.cancel();
    return controller.stream;
  }

  Future<void> _toggle(
    Map<String, Set<String>> store,
    String uid,
    String trekId,
  ) async {
    if (uid.isEmpty || trekId.isEmpty) return;
    final ids = store.putIfAbsent(uid, () => <String>{});
    if (!ids.remove(trekId)) ids.add(trekId);
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Stream<Set<String>> watchSavedTrekIds(String uid) => _watch(_saved, uid);

  @override
  Stream<Set<String>> watchPlannedTrekIds(String uid) => _watch(_planned, uid);

  @override
  Future<void> toggleSaveTrek(String uid, String trekId) =>
      _toggle(_saved, uid, trekId);

  @override
  Future<void> togglePlanTrek(String uid, String trekId) =>
      _toggle(_planned, uid, trekId);

  void dispose() => _changes.close();
}
