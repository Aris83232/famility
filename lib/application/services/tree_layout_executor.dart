import 'package:flutter/foundation.dart';

import '../../domain/entities/family_graph.dart';
import '../../domain/tree_layout/tree_layout.dart';
import '../../domain/tree_layout/tree_layout_engine.dart';
import '../../domain/tree_layout/tree_layout_options.dart';

/// Dispatches CPU work only. Riverpod, repository and database handles
/// stay on the caller's isolate.
class TreeLayoutExecutor {
  final int personThreshold;
  final int relationshipThreshold;

  const TreeLayoutExecutor({
    this.personThreshold = 100,
    this.relationshipThreshold = 100,
  }) : assert(personThreshold > 0),
       assert(relationshipThreshold > 0);

  bool usesWorker(FamilyGraph graph) {
    // Count the stored lists without building indexes on the UI isolate.
    return !kIsWeb &&
        (graph.people.length >= personThreshold ||
            graph.parentRelationships.length +
                    graph.partnerRelationships.length >=
                relationshipThreshold);
  }

  Future<TreeLayout> layout(
    FamilyGraph graph, {
    required TreeLayoutEngine engine,
    required TreeLayoutOptions options,
  }) async {
    if (!usesWorker(graph)) {
      return engine.layout(graph, options: options);
    }

    return compute<_LayoutRequest, TreeLayout>(_buildLayout, (
      graph: graph,
      engine: engine,
      options: options,
    ), debugLabel: 'Famility tree layout');
  }
}

typedef _LayoutRequest = ({
  FamilyGraph graph,
  TreeLayoutEngine engine,
  TreeLayoutOptions options,
});

// Top-level callback prevents capturing the provider or a widget.
TreeLayout _buildLayout(_LayoutRequest request) {
  return request.engine.layout(request.graph, options: request.options);
}
