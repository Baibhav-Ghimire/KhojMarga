import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/first_aid_repository.dart';

final firstAidRepositoryProvider =
    Provider<FirstAidRepository>((ref) => FirstAidRepository());

final firstAidGuidesProvider =
    FutureProvider((ref) => ref.watch(firstAidRepositoryProvider).getGuides());
