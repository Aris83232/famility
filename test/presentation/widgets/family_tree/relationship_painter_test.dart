import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';
import 'package:famility/presentation/widgets/family_tree/relationship_painter.dart';

import '../../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

TreeEdge createEdge({
  String source = 'p1',
  String target = 'p2',
  ParentRelationshipType type = ParentRelationshipType.biological,
  List<TreePoint> points = const [
    TreePoint(50, 20),
    TreePoint(50, 100),
    TreePoint(150, 100),
    TreePoint(150, 180),
  ],
}) {
  return TreeEdge.parentChild(
    relationship: fixtures.parent(source, target, type: type),
    points: points,
  );
}

void paintToCanvas(
  RelationshipPainter painter, {
  Size size = const Size(200, 200),
}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  try {
    painter.paint(canvas, size);
  } finally {
    final picture = recorder.endRecording();
    picture.dispose();
  }
}

void main() {
  final colors = ColorScheme.fromSeed(seedColor: Colors.blue);

  group('RelationshipPainter', () {
    test('handles empty edge collections', () {
      final painter = RelationshipPainter(edges: const [], colors: colors);

      expect(() => paintToCanvas(painter), returnsNormally);
    });

    test('paints solid relationship paths', () {
      final painter = RelationshipPainter(
        edges: [createEdge()],
        colors: colors,
      );

      expect(() => paintToCanvas(painter), returnsNormally);
    });

    test('paints dashed relationship paths', () {
      final painter = RelationshipPainter(
        edges: [createEdge(type: ParentRelationshipType.adoptive)],
        colors: colors,
      );

      expect(() => paintToCanvas(painter), returnsNormally);
    });

    test('handles unrouted edges', () {
      final painter = RelationshipPainter(
        edges: [createEdge(points: const [])],
        colors: colors,
      );

      expect(() => paintToCanvas(painter), returnsNormally);
    });

    test('handles invalid edge coordinates', () {
      final painter = RelationshipPainter(
        edges: [
          createEdge(
            points: const [TreePoint(double.nan, 0), TreePoint(100, 100)],
          ),
        ],
        colors: colors,
      );

      expect(() => paintToCanvas(painter), returnsNormally);
    });

    test('handles zero-length paths', () {
      final painter = RelationshipPainter(
        edges: [
          createEdge(
            type: ParentRelationshipType.adoptive,
            points: const [TreePoint(50, 50), TreePoint(50, 50)],
          ),
        ],
        colors: colors,
      );

      expect(() => paintToCanvas(painter), returnsNormally);
    });

    test('handles an empty canvas', () {
      final painter = RelationshipPainter(
        edges: [createEdge()],
        colors: colors,
      );

      expect(() => paintToCanvas(painter, size: Size.zero), returnsNormally);
    });

    test('highlights selected person relationships', () {
      final edge = createEdge();

      final normal = RelationshipPainter(edges: [edge], colors: colors);

      final selected = RelationshipPainter(
        edges: [edge],
        colors: colors,
        selectedPersonId: 'p1',
      );

      expect(
        selected.styleFor(edge).strokeWidth,
        normal.styleFor(edge).strokeWidth + 1,
      );
    });

    test('dims unrelated relationships', () {
      final edge = createEdge();

      final painter = RelationshipPainter(
        edges: [edge],
        colors: colors,
        selectedPersonId: 'other',
      );

      expect(painter.styleFor(edge).color.a, closeTo(0.25, 0.001));
    });

    test('supports disabling unrelated edge dimming', () {
      final edge = createEdge();

      final painter = RelationshipPainter(
        edges: [edge],
        colors: colors,
        selectedPersonId: 'other',
        dimUnrelatedEdges: false,
      );

      expect(painter.styleFor(edge).color.a, 1);
    });

    test('does not repaint unchanged inputs', () {
      final edge = createEdge();

      final first = RelationshipPainter(edges: [edge], colors: colors);

      final second = RelationshipPainter(edges: [edge], colors: colors);

      expect(second.shouldRepaint(first), isFalse);
    });

    test('repaints when selected person changes', () {
      final edge = createEdge();

      final first = RelationshipPainter(edges: [edge], colors: colors);

      final second = RelationshipPainter(
        edges: [edge],
        colors: colors,
        selectedPersonId: 'p1',
      );

      expect(second.shouldRepaint(first), isTrue);
    });

    test('repaints when edges change', () {
      final first = RelationshipPainter(edges: [createEdge()], colors: colors);

      final second = RelationshipPainter(
        edges: [createEdge(target: 'p3')],
        colors: colors,
      );

      expect(second.shouldRepaint(first), isTrue);
    });

    test('repaints when theme changes', () {
      final edge = createEdge();

      final first = RelationshipPainter(edges: [edge], colors: colors);

      final second = RelationshipPainter(
        edges: [edge],
        colors: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      );

      expect(second.shouldRepaint(first), isTrue);
    });

    test('repaints when dimming configuration changes', () {
      final edge = createEdge();

      final first = RelationshipPainter(edges: [edge], colors: colors);

      final second = RelationshipPainter(
        edges: [edge],
        colors: colors,
        dimUnrelatedEdges: false,
      );

      expect(second.shouldRepaint(first), isTrue);
    });

    test('protects edge collection from mutation', () {
      final edges = [createEdge()];

      final painter = RelationshipPainter(edges: edges, colors: colors);

      edges.clear();

      expect(painter.edges, hasLength(1));

      expect(() => painter.edges.clear(), throwsUnsupportedError);
    });

    test('does not intercept touch interactions', () {
      final painter = RelationshipPainter(
        edges: [createEdge()],
        colors: colors,
      );

      expect(painter.hitTest(const Offset(50, 50)), isFalse);
    });

    testWidgets('renders inside a CustomPaint widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CustomPaint(
                size: const Size(200, 200),
                painter: RelationshipPainter(
                  edges: [
                    createEdge(),
                    createEdge(
                      source: 'p2',
                      target: 'p3',
                      type: ParentRelationshipType.step,
                    ),
                  ],
                  colors: colors,
                  selectedPersonId: 'p1',
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is RelationshipPainter,
        ),
        findsOneWidget,
      );
    });
  });
}
