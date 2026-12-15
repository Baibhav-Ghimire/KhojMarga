import 'dart:async';
import 'package:khojmarga/features/profile/data/profile_repository.dart';
import 'package:khojmarga/features/profile/domain/user_profile.dart';

class FakeProfileRepository implements ProfileRepository {
  final Map<String, UserProfile> _profiles = {};
  final StreamController<UserProfile?> _controller = StreamController<UserProfile?>.broadcast();

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    _controller.add(_profiles[uid]);
    return _controller.stream;
  }

  @override
  Future<UserProfile?> getProfile(String uid) async {
    return _profiles[uid];
  }

  @override
  Future<UserProfile> ensureProfileExists({
    required String uid,
    required String email,
    String? displayName,
  }) async {
    if (_profiles.containsKey(uid)) {
      return _profiles[uid]!;
    }

    final newProfile = UserProfile(
      uid: uid,
      email: email,
      fullName: displayName ?? 'Trekker',
    );
    _profiles[uid] = newProfile;
    _controller.add(newProfile);
    return newProfile;
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    _profiles[profile.uid] = profile;
    _controller.add(profile);
  }
}
