import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/family_graph.dart';
import '../services/family_graph_service.dart';
import 'repository_providers.dart';

final familyGraphServiceProvider = Provider<FamilyGraphService>((ref) {
  return FamilyGraphService(
    ref.watch(personRepositoryProvider),
    ref.watch(parentRelationshipRepositoryProvider),
    ref.watch(partnerRelationshipRepositoryProvider),
  );
});

final familyGraphProvider = FutureProvider.autoDispose
    .family<FamilyGraph, String>((ref, familyId) {
      return ref.watch(familyGraphServiceProvider).getGraph(familyId);
    });
