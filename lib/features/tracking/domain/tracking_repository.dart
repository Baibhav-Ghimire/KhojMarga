import 'track_session.dart';

abstract class TrackingRepository {
  Future<void> saveTrackSession(TrackSession session);

  Future<List<TrackSession>> getUserTrackHistory(String userId);

  Future<TrackSession?> getTrackSessionById(String id);

  Future<void> deleteTrackSession(String id);
}
