import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/tree_layout/tree_edge.dart';
import 'relationship_style.dart';

class RelationshipPainter extends CustomPainter {
  final List<TreeEdge> edges;
  final ColorScheme colors;
  final String? selectedPersonId;
  final bool dimUnrelatedEdges;

  RelationshipPainter({
    required List<TreeEdge> edges,
    required this.colors,
    this.selectedPersonId,
    this.dimUnrelatedEdges = true,
  }) : edges = List.unmodifiable(edges);

  RelationshipStyle styleFor(TreeEdge edge) {
    final style = RelationshipStyle.forEdge(edge, colors);

    final selectedId = selectedPersonId;

    if (selectedId == null) {
      return style;
    }

    if (edge.involvesPerson(selectedId)) {
      return style.copyWith(strokeWidth: style.strokeWidth + 1);
    }

    if (dimUnrelatedEdges) {
      return style.copyWith(color: style.color.withValues(alpha: 0.25));
    }

    return style;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (edges.isEmpty || size.isEmpty) {
      return;
    }

    canvas.save();

    try {
      canvas.clipRect(Offset.zero & size);

      final selectedId = selectedPersonId;

      for (final edge in edges) {
        if (selectedId != null && edge.involvesPerson(selectedId)) {
          continue;
        }

        _paintEdge(canvas, edge);
      }

      if (selectedId != null) {
        for (final edge in edges) {
          if (edge.involvesPerson(selectedId)) {
            _paintEdge(canvas, edge);
          }
        }
      }
    } finally {
      canvas.restore();
    }
  }

  void _paintEdge(Canvas canvas, TreeEdge edge) {
    if (!edge.isRouted) return;

    if (edge.points.any((point) => !point.x.isFinite || !point.y.isFinite)) {
      return;
    }

    final style = styleFor(edge);

    final paint = Paint()
      ..color = style.color
      ..strokeWidth = style.strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final path = Path()..moveTo(edge.points.first.x, edge.points.first.y);

    for (var i = 1; i < edge.points.length; i++) {
      final point = edge.points[i];

      path.lineTo(point.x, point.y);
    }

    if (style.isDashed) {
      _paintDashedPath(canvas, path, paint, style);
    } else {
      canvas.drawPath(path, paint);
    }
  }

  void _paintDashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    RelationshipStyle style,
  ) {
    final interval = style.dashLength + style.gapLength;

    if (!interval.isFinite || interval <= 0) {
      canvas.drawPath(path, paint);
      return;
    }

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;

      while (distance < metric.length) {
        final end = math.min(distance + style.dashLength, metric.length);

        final segment = metric.extractPath(distance, end);

        canvas.drawPath(segment, paint);

        distance += interval;
      }
    }
  }

  @override
  bool shouldRepaint(covariant RelationshipPainter oldDelegate) {
    if (colors != oldDelegate.colors ||
        selectedPersonId != oldDelegate.selectedPersonId ||
        dimUnrelatedEdges != oldDelegate.dimUnrelatedEdges ||
        edges.length != oldDelegate.edges.length) {
      return true;
    }

    for (var i = 0; i < edges.length; i++) {
      if (!identical(edges[i], oldDelegate.edges[i])) {
        return true;
      }
    }

    return false;
  }

  @override
  bool? hitTest(Offset position) => false;
}
