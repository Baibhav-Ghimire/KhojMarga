import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/pending_sos_local_datasource.dart';
import '../../data/repositories/pending_sos_repository.dart';

final pendingSosLocalDataSourceProvider =
    Provider<PendingSosLocalDataSource>(
  (ref) => PendingSosLocalDataSource(),
);

final pendingSosRepositoryProvider = Provider<PendingSosRepository>(
  (ref) => PendingSosRepository(
    ref.watch(pendingSosLocalDataSourceProvider),
  ),
);
