import '../datasources/pending_sos_local_datasource.dart';
import '../models/pending_sos_alert.dart';

class PendingSosRepository {
  PendingSosRepository(this.localDataSource, {this.maxRetries = 5});

  final PendingSosLocalDataSource localDataSource;
  final int maxRetries;

  Future<void> enqueue(PendingSosAlert alert) =>
      localDataSource.enqueue(alert);

  Future<List<PendingSosAlert>> fetchPending() =>
      localDataSource.fetchPending();

  Future<void> markSent(String id) =>
      localDataSource.updateStatus(id: id, status: 'sent');

  Future<void> recordFailure(String id) =>
      localDataSource.updateStatus(
        id: id,
        status: 'failed',
        retryIncrement: 1,
        maxRetries: maxRetries,
      );

  Future<void> removeSent(String id) => localDataSource.delete(id);
}
