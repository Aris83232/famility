import 'dart:math' as math;

import '../entities/family_graph.dart';
import 'connected_component_resolver.dart';
import 'generation_resolver.dart';
import 'node_positioning_result.dart';
import 'tree_layout_options.dart';
import 'tree_node.dart';
import 'tree_point.dart';

class NodePositioner {
  final GenerationResolver generationResolver;
  final ConnectedComponentResolver componentResolver;

  const NodePositioner({
    this.generationResolver = const GenerationResolver(),
    this.componentResolver = const ConnectedComponentResolver(),
  });

  NodePositioningResult position(
    FamilyGraph graph, {
    TreeLayoutOptions options = const TreeLayoutOptions(),
  }) {
    if (graph.activePeople.isEmpty) {
      return NodePositioningResult.empty();
    }

    final resolution = generationResolver.resolve(graph);

    final components = componentResolver.resolve(graph);

    final nodes = <TreeNode>[];

    double componentX = options.padding;
    double maximumBottom = 0;

    for (final component in components) {
      final rows = <int, List<String>>{};

      for (final personId in component) {
        final generation = resolution.generationOf(personId) ?? 0;

        rows.putIfAbsent(generation, () => []).add(personId);
      }

      final generationNumbers = rows.keys.toList()..sort();

      final orderedRows = <int, List<String>>{};
      final rowWidths = <int, double>{};

      final previousPositions = <String, double>{};

      double componentWidth = 0;

      for (final generation in generationNumbers) {
        final ordered = _orderRow(
          graph: graph,
          personIds: rows[generation]!,
          previousPositions: previousPositions,
        );

        orderedRows[generation] = ordered;

        final width = _calculateRowWidth(graph, ordered, options);

        rowWidths[generation] = width;

        componentWidth = math.max(componentWidth, width);

        double temporaryX = 0;

        for (var i = 0; i < ordered.length; i++) {
          previousPositions[ordered[i]] = temporaryX + options.nodeWidth / 2;

          temporaryX += options.nodeWidth;

          if (i < ordered.length - 1) {
            temporaryX += _spacingBetween(
              graph,
              ordered[i],
              ordered[i + 1],
              options,
            );
          }
        }
      }

      for (final generation in generationNumbers) {
        final ordered = orderedRows[generation]!;
        final rowWidth = rowWidths[generation]!;

        double x = componentX + (componentWidth - rowWidth) / 2;

        final y = options.padding + generation * options.generationHeight;

        for (var i = 0; i < ordered.length; i++) {
          final person = graph.personById(ordered[i])!;

          final node = TreeNode(
            person: person,
            generation: generation,
            position: TreePoint(x, y),
            width: options.nodeWidth,
            height: options.nodeHeight,
          );

          nodes.add(node);

          maximumBottom = math.max(maximumBottom, node.bottom);

          x += options.nodeWidth;

          if (i < ordered.length - 1) {
            x += _spacingBetween(graph, ordered[i], ordered[i + 1], options);
          }
        }
      }

      componentX += componentWidth + options.componentSpacing;
    }

    final width = componentX - options.componentSpacing + options.padding;

    final height = maximumBottom + options.padding;

    return NodePositioningResult(
      nodes: nodes,
      width: width,
      height: height,
      unresolvedPersonIds: resolution.unresolvedPersonIds,
    );
  }

  List<String> _orderRow({
    required FamilyGraph graph,
    required List<String> personIds,
    required Map<String, double> previousPositions,
  }) {
    final remaining = personIds.toSet();

    final sorted = personIds.toList();

    final scores = <String, double>{
      for (final id in sorted)
        id: _parentPosition(graph, id, previousPositions),
    };

    sorted.sort((first, second) {
      final comparison = scores[first]!.compareTo(scores[second]!);

      if (comparison != 0) {
        return comparison;
      }

      return first.compareTo(second);
    });

    final ordered = <String>[];

    for (final id in sorted) {
      if (!remaining.remove(id)) continue;

      ordered.add(id);

      final partners =
          graph
              .partnerPeopleOf(id)
              .map((person) => person.id)
              .where(remaining.contains)
              .toSet()
              .toList()
            ..sort();

      for (final partnerId in partners) {
        if (remaining.remove(partnerId)) {
          ordered.add(partnerId);
        }
      }
    }

    return ordered;
  }

  double _parentPosition(
    FamilyGraph graph,
    String personId,
    Map<String, double> previousPositions,
  ) {
    final parentPositions = graph
        .parentPeopleOf(personId)
        .map((person) => person.id)
        .toSet()
        .map((id) => previousPositions[id])
        .whereType<double>()
        .toList();

    if (parentPositions.isEmpty) {
      return double.infinity;
    }

    final sum = parentPositions.fold<double>(
      0,
      (total, position) => total + position,
    );

    return sum / parentPositions.length;
  }

  double _calculateRowWidth(
    FamilyGraph graph,
    List<String> personIds,
    TreeLayoutOptions options,
  ) {
    if (personIds.isEmpty) return 0;

    double width = personIds.length * options.nodeWidth;

    for (var i = 0; i < personIds.length - 1; i++) {
      width += _spacingBetween(graph, personIds[i], personIds[i + 1], options);
    }

    return width;
  }

  double _spacingBetween(
    FamilyGraph graph,
    String firstId,
    String secondId,
    TreeLayoutOptions options,
  ) {
    if (graph.arePartners(firstId, secondId)) {
      return options.partnerSpacing;
    }

    return options.horizontalSpacing;
  }
}
