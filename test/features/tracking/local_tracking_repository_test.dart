import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khojmarga/features/tracking/data/local_tracking_repository.dart';
import 'package:khojmarga/features/tracking/domain/track_point.dart';
import 'package:khojmarga/features/tracking/domain/track_session.dart';
import 'package:khojmarga/features/tracking/domain/tracking_metrics.dart';

TrackSession session(
  String id, {
  String userId = 'user-1',
  String name = 'Poon Hill',
  DateTime? startedAt,
  int pointCount = 3,
}) {
  final start = startedAt ?? DateTime.utc(2025, 1, 15, 6);
  return TrackSession(
    id: id,
    userId: userId,
    trekId: 'ghorepani-poon-hill',
    name: name,
    startedAt: start,
    endedAt: start.add(const Duration(hours: 2)),
    metrics: const TrackingMetrics(
      distanceMeters: 5123.5,
      elevationGainMeters: 810,
      elevationLossMeters: 95.5,
      elapsedDuration: Duration(hours: 2),
      movingDuration: Duration(hours: 1, minutes: 50),
      currentSpeedMps: 1.1,
      averageSpeedMps: 0.71,
    ),
    points: [
      for (var i = 0; i < pointCount; i++)
        TrackPoint(
          latitude: 28.4 + 0.001 * i,
          longitude: 83.7 + 0.0005 * i,
          elevationMeters: 2800.0 + 3 * i,
          timestamp: start.add(Duration(seconds: 3 * i)),
          horizontalAccuracyMeters: 6.5,
        ),
    ],
    gpxData: '<gpx>$id</gpx>',
  );
}

void main() {
  late Directory dir;
  late LocalTrackingRepository repo;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('khoj_tracks_test_');
    repo = LocalTrackingRepository(() async => dir);
  });

  Directory tracksDir() => Directory(
    '${dir.path}${Platform.pathSeparator}${LocalTrackingRepository.directoryName}',
  );

  void cleanup() => dir.deleteSync(recursive: true);

  group('persistence across restarts', () {
    test('a saved trek is fully restored by a brand-new repository', () async {
      await repo.saveTrackSession(session('abc-123'));

      // A new instance proves the data came from disk, not memory.
      final reopened = LocalTrackingRepository(() async => dir);
      final history = await reopened.getUserTrackHistory('user-1');

      expect(history.length, 1);
      final restored = history.single;
      expect(restored.id, 'abc-123');
      expect(restored.name, 'Poon Hill');
      expect(restored.trekId, 'ghorepani-poon-hill');
      expect(restored.metrics.distanceMeters, 5123.5);
      expect(restored.metrics.elevationGainMeters, 810);
      expect(restored.metrics.elevationLossMeters, 95.5);
      expect(restored.metrics.elapsedDuration, const Duration(hours: 2));
      expect(restored.points.length, 3);
      expect(restored.points.first.latitude, 28.4);
      expect(restored.points.last.elevationMeters, 2806.0);
      expect(restored.gpxData, '<gpx>abc-123</gpx>');
      cleanup();
    });

    test('a large recording survives the round trip', () async {
      await repo.saveTrackSession(session('big', pointCount: 8000));

      final restored = await repo.getTrackSessionById('big');

      expect(restored, isNotNull);
      expect(restored!.points.length, 8000);
      cleanup();
    });

    test('saving the same id again updates it instead of duplicating', () async {
      await repo.saveTrackSession(session('a', name: 'First name'));
      await repo.saveTrackSession(session('a', name: 'Renamed'));

      final history = await repo.getUserTrackHistory('user-1');

      expect(history.length, 1);
      expect(history.single.name, 'Renamed');
      cleanup();
    });

    test('leaves no temporary files behind', () async {
      await repo.saveTrackSession(session('a'));
      await repo.saveTrackSession(session('b'));

      final names = tracksDir()
          .listSync()
          .map((e) => e.path.split(Platform.pathSeparator).last)
          .toList()
        ..sort();

      expect(names, ['a.json', 'b.json']);
      cleanup();
    });
  });

  group('history', () {
    test('is empty before anything is recorded', () async {
      expect(await repo.getUserTrackHistory('user-1'), isEmpty);
      cleanup();
    });

    test('returns newest first and only the requested user\'s treks', () async {
      await repo.saveTrackSession(
        session('old', startedAt: DateTime.utc(2025, 1, 1, 6)),
      );
      await repo.saveTrackSession(
        session('new', startedAt: DateTime.utc(2025, 1, 20, 6)),
      );
      await repo.saveTrackSession(
        session('mid', startedAt: DateTime.utc(2025, 1, 10, 6)),
      );
      await repo.saveTrackSession(session('theirs', userId: 'user-2'));

      final mine = await repo.getUserTrackHistory('user-1');
      final theirs = await repo.getUserTrackHistory('user-2');

      expect(mine.map((s) => s.id).toList(), ['new', 'mid', 'old']);
      expect(theirs.map((s) => s.id).toList(), ['theirs']);
      expect(await repo.getUserTrackHistory('nobody'), isEmpty);
      expect(await repo.getUserTrackHistory('  '), isEmpty);
      cleanup();
    });

    test('a damaged file is skipped, not fatal to the whole history', () async {
      await repo.saveTrackSession(session('good'));
      File(
        '${tracksDir().path}${Platform.pathSeparator}broken.json',
      ).writeAsStringSync('{ this is not json');
      File(
        '${tracksDir().path}${Platform.pathSeparator}wrongshape.json',
      ).writeAsStringSync('[1, 2, 3]');
      File(
        '${tracksDir().path}${Platform.pathSeparator}incomplete.json',
      ).writeAsStringSync('{"id": "incomplete"}');

      final history = await repo.getUserTrackHistory('user-1');

      expect(history.map((s) => s.id).toList(), ['good']);
      cleanup();
    });

    test('ignores stray non-json files such as an interrupted write', () async {
      await repo.saveTrackSession(session('good'));
      File(
        '${tracksDir().path}${Platform.pathSeparator}good.json.tmp',
      ).writeAsStringSync('partial');

      final history = await repo.getUserTrackHistory('user-1');

      expect(history.length, 1);
      cleanup();
    });
  });

  group('lookup and delete', () {
    test('getTrackSessionById finds it, or returns null', () async {
      await repo.saveTrackSession(session('a'));

      expect((await repo.getTrackSessionById('a'))!.name, 'Poon Hill');
      expect(await repo.getTrackSessionById('missing'), isNull);
      cleanup();
    });

    test('getTrackSessionById reports a damaged file clearly', () async {
      await repo.saveTrackSession(session('a'));
      File(
        '${tracksDir().path}${Platform.pathSeparator}a.json',
      ).writeAsStringSync('nope');

      var message = '';
      try {
        await repo.getTrackSessionById('a');
      } on TrackingStorageException catch (e) {
        message = e.message;
      }

      expect(message, contains('could not be read'));
      cleanup();
    });

    test('delete removes only that trek, and survives a restart', () async {
      await repo.saveTrackSession(session('a'));
      await repo.saveTrackSession(session('b'));

      await repo.deleteTrackSession('a');

      final reopened = LocalTrackingRepository(() async => dir);
      final ids = (await reopened.getUserTrackHistory('user-1'))
          .map((s) => s.id)
          .toList();
      expect(ids, ['b']);
      expect(await reopened.getTrackSessionById('a'), isNull);
      cleanup();
    });

    test('deleting something that does not exist is harmless', () async {
      await repo.deleteTrackSession('never-existed');
      await repo.saveTrackSession(session('a'));
      await repo.deleteTrackSession('never-existed');

      expect((await repo.getUserTrackHistory('user-1')).length, 1);
      cleanup();
    });
  });

  group('safety of file names', () {
    test('ids that could escape the folder are refused on save', () async {
      for (final bad in ['../evil', 'a/b', r'a\b', 'a.b', '', ' ', 'x' * 200]) {
        var threw = false;
        try {
          await repo.saveTrackSession(session(bad.isEmpty ? 'placeholder' : 'ok')
              .copyIdForTest(bad));
        } on ArgumentError {
          threw = true;
        } catch (_) {
          // TrackSession itself already rejects an empty/blank id.
          threw = true;
        }
        expect(threw, isTrue);
      }
      // Nothing was written anywhere, including outside the tracks folder.
      expect(tracksDir().existsSync(), isFalse);
      expect(File('${dir.parent.path}${Platform.pathSeparator}evil.json').existsSync(), isFalse);
      cleanup();
    });

    test('unsafe ids are ignored on lookup and delete', () async {
      await repo.saveTrackSession(session('a'));

      expect(await repo.getTrackSessionById('../a'), isNull);
      await repo.deleteTrackSession('../a');
      await repo.deleteTrackSession('a/../a');

      expect((await repo.getUserTrackHistory('user-1')).length, 1);
      cleanup();
    });

    test('isSafeId accepts the ids the app generates', () {
      expect(LocalTrackingRepository.isSafeId('1736920800000000-4123456789'), isTrue);
      expect(LocalTrackingRepository.isSafeId('abc_DEF-123'), isTrue);
      expect(LocalTrackingRepository.isSafeId('../x'), isFalse);
      expect(LocalTrackingRepository.isSafeId(''), isFalse);
      cleanup();
    });
  });
}

extension on TrackSession {
  /// Same session under a different id (the id field is final).
  TrackSession copyIdForTest(String id) => TrackSession(
    id: id,
    userId: userId,
    trekId: trekId,
    name: name,
    startedAt: startedAt,
    endedAt: endedAt,
    metrics: metrics,
    points: points,
    gpxData: gpxData,
  );
}
