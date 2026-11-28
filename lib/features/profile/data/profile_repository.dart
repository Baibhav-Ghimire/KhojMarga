import '../domain/user_profile.dart';

abstract class ProfileRepository {
  /// Emits real-time updates for the user profile with the given [uid].
  Stream<UserProfile?> watchProfile(String uid);

  /// Returns the current profile snapshot for [uid] or null.
  Future<UserProfile?> getProfile(String uid);

  /// Ensures a profile document exists for [uid].
  /// If missing, creates a default profile using [email] and optional [displayName].
  Future<UserProfile> ensureProfileExists({
    required String uid,
    required String email,
    String? displayName,
  });

  /// Updates an existing profile document in Firestore.
  Future<void> updateProfile(UserProfile profile);
}
