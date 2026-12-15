import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../data/firebase_profile_repository.dart';
import '../../data/profile_photo_service.dart';
import '../../data/profile_repository.dart';
import '../../domain/user_profile.dart';

// FirebaseAuth instance provider
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

// Stream of Firebase Auth User
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

// Profile Repository provider
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return FirebaseProfileRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

// Profile Photo Service provider
final profilePhotoServiceProvider = Provider<ProfilePhotoService>((ref) {
  return ProfilePhotoService();
});

// Current Auth User ID provider
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  return authState.value?.uid;
});

// Current User Profile Stream Provider
final profileStreamProvider = StreamProvider<UserProfile?>((ref) async* {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null) {
    yield null;
    return;
  }

  final repo = ref.watch(profileRepositoryProvider);

  // Ensure initial profile exists on document fetch
  await repo.ensureProfileExists(
    uid: user.uid,
    email: user.email ?? '',
    displayName: user.displayName,
  );

  yield* repo.watchProfile(user.uid);
});

// Alias for userProfileStreamProvider
final userProfileStreamProvider = profileStreamProvider;

// State class for Edit Profile screen form operations
class EditProfileState {
  final bool isSaving;
  final bool isUploadingPhoto;
  final double photoUploadProgress;
  final String? localPhotoPath;
  final bool clearExistingPhoto;
  final AppFailure? failure;

  const EditProfileState({
    this.isSaving = false,
    this.isUploadingPhoto = false,
    this.photoUploadProgress = 0.0,
    this.localPhotoPath,
    this.clearExistingPhoto = false,
    this.failure,
  });

  EditProfileState copyWith({
    bool? isSaving,
    bool? isUploadingPhoto,
    double? photoUploadProgress,
    String? localPhotoPath,
    bool clearLocalPhoto = false,
    bool? clearExistingPhoto,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return EditProfileState(
      isSaving: isSaving ?? this.isSaving,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      photoUploadProgress: photoUploadProgress ?? this.photoUploadProgress,
      localPhotoPath: clearLocalPhoto ? null : (localPhotoPath ?? this.localPhotoPath),
      clearExistingPhoto: clearExistingPhoto ?? this.clearExistingPhoto,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

// StateNotifier for Edit Profile
class EditProfileNotifier extends StateNotifier<EditProfileState> {
  final ProfileRepository _repository;
  final ProfilePhotoService _photoService;

  EditProfileNotifier(this._repository, this._photoService)
      : super(const EditProfileState());

  void setLocalPhoto(String path) {
    state = state.copyWith(
      localPhotoPath: path,
      clearExistingPhoto: false,
      clearFailure: true,
    );
  }

  void markRemovePhoto() {
    state = state.copyWith(
      clearLocalPhoto: true,
      clearExistingPhoto: true,
      clearFailure: true,
    );
  }

  Future<bool> saveProfile({
    required UserProfile currentProfile,
    required String fullName,
    required String bio,
    required String phone,
    required String? nationalityCode,
    required String? nationalityName,
  }) async {
    state = state.copyWith(isSaving: true, clearFailure: true);

    try {
      String? photoUrl = currentProfile.photoUrl;
      String? photoPath = currentProfile.photoPath;

      // Handle photo removal if requested
      if (state.clearExistingPhoto) {
        if (currentProfile.uid.isNotEmpty) {
          await _photoService.deleteProfilePhoto(currentProfile.uid);
        }
        photoUrl = null;
        photoPath = null;
      }
      // Handle local photo upload if a new local photo is selected
      else if (state.localPhotoPath != null) {
        state = state.copyWith(isUploadingPhoto: true, photoUploadProgress: 0.1);
        final file = File(state.localPhotoPath!);

        final uploadResult = await _photoService.uploadProfilePhoto(
          uid: currentProfile.uid,
          file: file,
          onProgress: (progress) {
            state = state.copyWith(photoUploadProgress: progress);
          },
        );

        photoUrl = uploadResult.url;
        photoPath = uploadResult.path;
        state = state.copyWith(isUploadingPhoto: false);
      }

      final updatedProfile = currentProfile.copyWith(
        fullName: fullName.trim(),
        bio: bio.trim(),
        phoneNumber: phone.trim(),
        nationalityCode: nationalityCode,
        nationalityName: nationalityName,
        photoUrl: photoUrl,
        photoPath: photoPath,
        clearBio: bio.trim().isEmpty,
        clearPhone: phone.trim().isEmpty,
        clearNationality: nationalityCode == null || nationalityCode.isEmpty,
        clearPhoto: state.clearExistingPhoto,
      );

      await _repository.updateProfile(updatedProfile);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      final failure = AppFailure.fromException(e);
      state = state.copyWith(
        isSaving: false,
        isUploadingPhoto: false,
        failure: failure,
      );
      return false;
    }
  }
}

final editProfileNotifierProvider =
    StateNotifierProvider.autoDispose<EditProfileNotifier, EditProfileState>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  final photoService = ref.watch(profilePhotoServiceProvider);
  return EditProfileNotifier(repo, photoService);
});
