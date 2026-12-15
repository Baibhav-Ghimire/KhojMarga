import 'dart:convert';
import 'dart:io';

import '../domain/emergency_info.dart';
import '../domain/emergency_validators.dart';

/// Storage contract for the emergency profile (US 1.5).
abstract class EmergencyInfoRepository {
  Future<EmergencyInfo> load(String userId);

  Future<void> save(String userId, EmergencyInfo info);
}

class EmergencyInfoStorageException implements Exception {
  final String message;

  const EmergencyInfoStorageException(this.message);

  @override
  String toString() => message;
}

/// Keeps the emergency profile in a JSON file on the device, so it is
/// readable with no network or sign-in round-trip (the "offline accessible"
/// requirement of US 1.5). One file per user.
class LocalEmergencyInfoRepository implements EmergencyInfoRepository {
  final Future<Directory> Function() _directory;

  LocalEmergencyInfoRepository(this._directory);

  Future<File> _fileFor(String userId) async {
    final dir = await _directory();
    // userId can contain characters that are unsafe in file names.
    final safe = userId.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_');
    return File(
      '${dir.path}${Platform.pathSeparator}emergency_info_$safe.json',
    );
  }

  @override
  Future<EmergencyInfo> load(String userId) async {
    if (userId.trim().isEmpty) return EmergencyInfo.empty;
    try {
      final file = await _fileFor(userId);
      if (!await file.exists()) return EmergencyInfo.empty;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        throw const FormatException('Unexpected emergency info format.');
      }
      return EmergencyInfo.fromMap(Map<String, dynamic>.from(decoded));
    } on FormatException {
      throw const EmergencyInfoStorageException(
        'Your saved emergency info could not be read.',
      );
    } on FileSystemException {
      throw const EmergencyInfoStorageException(
        'Could not access emergency info on this device.',
      );
    }
  }

  @override
  Future<void> save(String userId, EmergencyInfo info) async {
    if (userId.trim().isEmpty) {
      throw const EmergencyInfoStorageException(
        'Sign in to save emergency info.',
      );
    }
    final problem = EmergencyValidators.validateInfo(info);
    if (problem != null) throw ArgumentError(problem);

    try {
      final file = await _fileFor(userId);
      await file.parent.create(recursive: true);
      final stamped = info.copyWith(updatedAt: DateTime.now());
      // Write to a temp file then rename, so a crash mid-write can never
      // leave a half-written (unreadable) emergency card behind.
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode(stamped.toMap()), flush: true);
      await temp.rename(file.path);
    } on FileSystemException {
      throw const EmergencyInfoStorageException(
        'Could not save emergency info on this device.',
      );
    }
  }
}
