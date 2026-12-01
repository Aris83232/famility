import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/tree_layout/tree_layout.dart';
import '../../domain/tree_layout/tree_layout_engine.dart';
import '../../domain/tree_layout/tree_layout_options.dart';
import 'family_graph_providers.dart';

final treeLayoutEngineProvider = Provider<TreeLayoutEngine>((ref) {
  return const TreeLayoutEngine();
});

final treeLayoutOptionsProvider = Provider<TreeLayoutOptions>((ref) {
  return const TreeLayoutOptions();
});

final treeLayoutProvider = FutureProvider.autoDispose
    .family<TreeLayout, String>((ref, familyId) async {
      final engine = ref.watch(treeLayoutEngineProvider);

      final options = ref.watch(treeLayoutOptionsProvider);

      final graph = await ref.watch(familyGraphProvider(familyId).future);

      return engine.layout(graph, options: options);
    });
