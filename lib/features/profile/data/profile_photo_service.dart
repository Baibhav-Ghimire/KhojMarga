import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';

class PhotoUploadResult {
  final String url;
  final String path;

  const PhotoUploadResult({required this.url, required this.path});
}

class ProfilePhotoService {
  final ImagePicker _picker;
  final FirebaseStorage _storage;

  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB

  ProfilePhotoService({
    ImagePicker? picker,
    FirebaseStorage? storage,
  })  : _picker = picker ?? ImagePicker(),
        _storage = storage ?? FirebaseStorage.instance;

  /// Pick an image from gallery or camera, validate extension & size, and resize to max 1080px.
  Future<XFile?> pickAndValidateImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 80,
    );

    if (picked == null) return null;

    final pathLower = picked.path.toLowerCase();
    final isAllowedExtension = pathLower.endsWith('.jpg') ||
        pathLower.endsWith('.jpeg') ||
        pathLower.endsWith('.png') ||
        pathLower.endsWith('.webp');

    if (!isAllowedExtension) {
      throw const ValidationFailure(AppStrings.unsupportedImageType);
    }

    final length = await picked.length();
    if (length > maxFileSizeBytes) {
      throw const ValidationFailure(AppStrings.photoTooLarge);
    }

    return picked;
  }

  /// Uploads avatar image file to `users/{uid}/profile/avatar.jpg`.
  /// Provides progress stream via optional [onProgress] callback.
  Future<PhotoUploadResult> uploadProfilePhoto({
    required String uid,
    required File file,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final storagePath = 'users/$uid/profile/avatar.jpg';
      final ref = _storage.ref().child(storagePath);

      final metadata = SettableMetadata(
        contentType: _getContentType(file.path),
      );

      final uploadTask = ref.putFile(file, metadata);

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((event) {
          if (event.totalBytes > 0) {
            final double progress = event.bytesTransferred / event.totalBytes;
            onProgress(progress);
          }
        });
      }

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return PhotoUploadResult(url: downloadUrl, path: storagePath);
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }

  /// Deletes the user avatar image at `users/{uid}/profile/avatar.jpg`.
  Future<void> deleteProfilePhoto(String uid) async {
    try {
      final storagePath = 'users/$uid/profile/avatar.jpg';
      final ref = _storage.ref().child(storagePath);
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        throw AppFailure.fromException(e);
      }
    } catch (e) {
      throw AppFailure.fromException(e);
    }
  }

  String _getContentType(String filePath) {
    final lower = filePath.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
