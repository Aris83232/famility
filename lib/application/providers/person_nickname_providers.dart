import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/drift_person_nickname_repository.dart';
import '../../domain/repositories/person_nickname_repository.dart';
import '../services/person_nickname_service.dart';
import 'database_provider.dart';
import 'repository_providers.dart';
import 'service_providers.dart';

final personNicknameRepositoryProvider = Provider<PersonNicknameRepository>((
  ref,
) {
  return DriftPersonNicknameRepository(ref.watch(databaseProvider));
});

final personNicknameServiceProvider = Provider<PersonNicknameService>((ref) {
  return PersonNicknameService(
    ref.watch(personNicknameRepositoryProvider),
    personRepository: ref.watch(personRepositoryProvider),
    history: ref.watch(activityHistoryServiceProvider),
  );
});
