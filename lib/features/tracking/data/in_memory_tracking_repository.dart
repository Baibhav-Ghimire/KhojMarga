import '../domain/track_session.dart';
import '../domain/tracking_repository.dart';

class InMemoryTrackingRepository implements TrackingRepository {
  final Map<String, TrackSession> _sessions = {};

  @override
  Future<void> saveTrackSession(TrackSession session) async {
    _sessions[session.id] = session;
  }

  @override
  Future<List<TrackSession>> getUserTrackHistory(String userId) async {
    final sessions =
        _sessions.values.where((session) => session.userId == userId).toList()
          ..sort(
            (first, second) => second.startedAt.compareTo(first.startedAt),
          );
    return List.unmodifiable(sessions);
  }

  @override
  Future<TrackSession?> getTrackSessionById(String id) async => _sessions[id];

  @override
  Future<void> deleteTrackSession(String id) async {
    _sessions.remove(id);
  }
}
