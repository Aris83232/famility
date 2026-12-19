import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/tree_layout/tree_layout.dart';
import '../../domain/tree_layout/tree_layout_engine.dart';
import '../../domain/tree_layout/tree_layout_options.dart';
import '../services/tree_layout_executor.dart';
import 'family_graph_providers.dart';

final treeLayoutEngineProvider = Provider<TreeLayoutEngine>((ref) {
  return const TreeLayoutEngine();
});

final treeLayoutOptionsProvider = Provider<TreeLayoutOptions>((ref) {
  return const TreeLayoutOptions();
});

final treeLayoutExecutorProvider = Provider<TreeLayoutExecutor>((ref) {
  return const TreeLayoutExecutor();
});

final treeLayoutProvider = FutureProvider.autoDispose
    .family<TreeLayout, String>((ref, familyId) async {
      final engine = ref.watch(treeLayoutEngineProvider);

      final options = ref.watch(treeLayoutOptionsProvider);

      final executor = ref.watch(treeLayoutExecutorProvider);

      final graph = await ref.watch(familyGraphProvider(familyId).future);

      return executor.layout(graph, engine: engine, options: options);
    });
