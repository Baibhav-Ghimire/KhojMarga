import 'dart:convert';
import 'dart:io';

import '../domain/track_session.dart';
import '../domain/tracking_repository.dart';

class TrackingStorageException implements Exception {
  final String message;

  const TrackingStorageException(this.message);

  @override
  String toString() => message;
}

/// Persists recorded treks on the device (US 3.3 – track history), one JSON
/// file per session, so history survives an app restart and works offline.
///
/// Implements the same [TrackingRepository] contract as
/// `InMemoryTrackingRepository`, so it is a drop-in replacement.
class LocalTrackingRepository implements TrackingRepository {
  static const String directoryName = 'khojmarga_tracks';

  /// Session ids become file names, so only characters that are safe in a
  /// file name (and cannot escape the folder) are accepted.
  static final RegExp _safeId = RegExp(r'^[A-Za-z0-9_\-]{1,128}$');

  final Future<Directory> Function() _baseDirectory;

  LocalTrackingRepository(this._baseDirectory);

  static bool isSafeId(String id) => _safeId.hasMatch(id);

  Future<Directory> _sessionsDirectory({bool create = false}) async {
    final base = await _baseDirectory();
    final directory = Directory(
      '${base.path}${Platform.pathSeparator}$directoryName',
    );
    if (create && !await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  File _fileIn(Directory directory, String id) =>
      File('${directory.path}${Platform.pathSeparator}$id.json');

  @override
  Future<void> saveTrackSession(TrackSession session) async {
    if (!isSafeId(session.id)) {
      throw ArgumentError.value(
        session.id,
        'session.id',
        'Use only letters, digits, "-" and "_".',
      );
    }
    try {
      final directory = await _sessionsDirectory(create: true);
      final file = _fileIn(directory, session.id);
      // Write to a temp file, then rename: a crash mid-write can never
      // leave a half-written (unreadable) trek in the history.
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode(session.toMap()), flush: true);
      await temp.rename(file.path);
    } on FileSystemException {
      throw const TrackingStorageException(
        'Could not save this trek on the device.',
      );
    }
  }

  @override
  Future<List<TrackSession>> getUserTrackHistory(String userId) async {
    if (userId.trim().isEmpty) return const [];
    final List<File> files;
    try {
      final directory = await _sessionsDirectory();
      if (!await directory.exists()) return const [];
      files = await directory
          .list()
          .where((entity) => entity is File && entity.path.endsWith('.json'))
          .cast<File>()
          .toList();
    } on FileSystemException {
      throw const TrackingStorageException(
        'Could not read your track history from the device.',
      );
    }

    final sessions = <TrackSession>[];
    for (final file in files) {
      try {
        final session = await _readSession(file);
        if (session.userId == userId) sessions.add(session);
      } on FormatException {
        // One damaged file must not hide the rest of the history.
        continue;
      } on ArgumentError {
        continue;
      } on FileSystemException {
        continue;
      }
    }
    sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return List.unmodifiable(sessions);
  }

  @override
  Future<TrackSession?> getTrackSessionById(String id) async {
    if (!isSafeId(id)) return null;
    try {
      final directory = await _sessionsDirectory();
      final file = _fileIn(directory, id);
      if (!await file.exists()) return null;
      return await _readSession(file);
    } on FormatException {
      throw const TrackingStorageException(
        'This saved trek could not be read.',
      );
    } on ArgumentError {
      throw const TrackingStorageException(
        'This saved trek could not be read.',
      );
    } on FileSystemException {
      throw const TrackingStorageException(
        'Could not read this trek from the device.',
      );
    }
  }

  @override
  Future<void> deleteTrackSession(String id) async {
    if (!isSafeId(id)) return;
    try {
      final directory = await _sessionsDirectory();
      final file = _fileIn(directory, id);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      throw const TrackingStorageException(
        'Could not delete this trek from the device.',
      );
    }
  }

  Future<TrackSession> _readSession(File file) async {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map) {
      throw const FormatException('Track session file is not an object.');
    }
    return TrackSession.fromMap(Map<String, dynamic>.from(decoded));
  }
}
