import 'dart:math' as math;

import '../entities/family_graph.dart';
import 'connected_component_resolver.dart';
import 'family_grouping_resolver.dart';
import 'family_row_orderer.dart';
import 'generation_resolver.dart';
import 'node_positioning_result.dart';
import 'tree_layout_options.dart';
import 'tree_node.dart';
import 'tree_point.dart';

class NodePositioner {
  final GenerationResolver generationResolver;
  final ConnectedComponentResolver componentResolver;
  final FamilyGroupingResolver groupingResolver;
  final FamilyRowOrderer rowOrderer;

  const NodePositioner({
    this.generationResolver = const GenerationResolver(),
    this.componentResolver = const ConnectedComponentResolver(),
    this.groupingResolver = const FamilyGroupingResolver(),
    this.rowOrderer = const FamilyRowOrderer(),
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

    final partnerGroups = groupingResolver.resolvePartnerGroups(graph);

    final parentalGroups = groupingResolver.resolveParentalGroups(graph);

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
        final ordered = rowOrderer.order(
          graph: graph,
          personIds: rows[generation]!,
          previousPositions: previousPositions,
          partnerGroups: partnerGroups,
          parentalGroups: parentalGroups,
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
