import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/drift_family_repository.dart';
import '../../data/repositories/drift_parent_relationship_repository.dart';
import '../../data/repositories/drift_partner_relationship_repository.dart';
import '../../data/repositories/drift_person_repository.dart';
import '../../data/repositories/drift_relationship_event_repository.dart';
import '../../domain/repositories/family_repository.dart';
import '../../domain/repositories/parent_relationship_repository.dart';
import '../../domain/repositories/partner_relationship_repository.dart';
import '../../domain/repositories/person_repository.dart';
import '../../domain/repositories/relationship_event_repository.dart';
import 'database_provider.dart';
import '../../data/repositories/drift_history_repository.dart';
import '../../domain/repositories/history_repository.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftFamilyRepository(database);
});

final personRepositoryProvider = Provider<PersonRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftPersonRepository(database);
});

final parentRelationshipRepositoryProvider =
    Provider<ParentRelationshipRepository>((ref) {
      final database = ref.watch(databaseProvider);
      return DriftParentRelationshipRepository(database);
    });

final partnerRelationshipRepositoryProvider =
    Provider<PartnerRelationshipRepository>((ref) {
      final database = ref.watch(databaseProvider);
      return DriftPartnerRelationshipRepository(database);
    });

final relationshipEventRepositoryProvider =
    Provider<RelationshipEventRepository>((ref) {
      final database = ref.watch(databaseProvider);
      return DriftRelationshipEventRepository(database);
    });

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return DriftHistoryRepository(database);
});
