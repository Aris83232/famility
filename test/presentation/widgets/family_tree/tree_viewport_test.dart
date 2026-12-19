import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/domain/tree_layout/tree_layout.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';
import 'package:famility/presentation/widgets/family_tree/family_tree_view.dart';
import 'package:famility/presentation/widgets/family_tree/person_node.dart';
import 'package:famility/presentation/widgets/family_tree/relationship_painter.dart';
import 'package:famility/presentation/widgets/family_tree/tree_viewport_index.dart';

import '../../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

TreeLayout _row(int count, {String prefix = 'p', List<TreeEdge>? edges}) {
  final nodes = [
    for (var i = 0; i < count; i++)
      TreeNode(
        person: fixtures.person('$prefix$i'),
        generation: 0,
        position: TreePoint(20.0 + i * 240, 40),
        width: 180,
        height: 90,
      ),
  ];
  return TreeLayout(
    familyId: 'family-1',
    nodes: nodes,
    edges:
        edges ??
        [
          for (var i = 1; i < count; i++)
            TreeEdge.partner(
              relationship: fixtures.partner(nodes[i - 1].id, nodes[i].id),
              points: [nodes[i - 1].rightCenter, nodes[i].leftCenter],
            ),
        ],
    width: 240.0 * count,
    height: 320,
  );
}

TreeLayout _shiftedRow() {
  final row = _row(100);
  return TreeLayout(
    familyId: row.familyId,
    nodes: [
      for (final node in row.nodes)
        node.copyWith(position: TreePoint(node.left + 2400, node.top)),
    ],
    edges: const [],
    width: row.width + 2400,
    height: row.height,
  );
}

TreeEdge _line(String id, List<TreePoint> points) => TreeEdge.parentChild(
  relationship: fixtures.parent('p0', id),
  points: points,
);

Widget _app(
  TreeLayout layout, {
  TransformationController? controller,
  String? selected,
  ValueChanged<String>? onTap,
  VoidCallback? onBackground,
  double width = 480,
}) => MaterialApp(
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        height: 260,
        child: FamilyTreeView(
          layout: layout,
          transformationController: controller,
          selectedPersonId: selected,
          onPersonTap: onTap,
          onBackgroundTap: onBackground,
        ),
      ),
    ),
  ),
);

Finder _person(String id) => find.byKey(ValueKey('tree-person-$id'));

RelationshipPainter _painter(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is RelationshipPainter,
  );
  return tester.widget<CustomPaint>(finder).painter! as RelationshipPainter;
}

TransformationController _controller() {
  final controller = TransformationController();
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  group('TreeViewportIndex', () {
    test('includes partially visible cards and exact boundaries', () {
      final index = TreeViewportIndex(_row(10));
      final visible = index.query(const Rect.fromLTRB(200, 50, 261, 100));
      expect(visible.nodes.map((node) => node.id), ['p0', 'p1']);
      expect(visible.edges, hasLength(1));
    });

    test('includes a connector with both endpoints outside the viewport', () {
      final edge = _line('p99', const [
        TreePoint(110, 20),
        TreePoint(23870, 20),
      ]);
      final index = TreeViewportIndex(_row(100, edges: [edge]));
      final visible = index.query(const Rect.fromLTWH(6000, 0, 100, 30));
      expect(visible.edges, [edge]);
      expect(visible.nodes, isEmpty);
    });

    test('does not paint the empty interior of a bent route', () {
      final edge = _line('p4', const [
        TreePoint(110, 40),
        TreePoint(110, 250),
        TreePoint(1070, 250),
        TreePoint(1070, 40),
      ]);
      final index = TreeViewportIndex(_row(5, edges: [edge]));
      expect(
        index.query(const Rect.fromLTWH(320, 140, 100, 50)).edges,
        isEmpty,
      );
    });

    test('preserves edge order and returns a multi-segment edge once', () {
      final first = _line('p4', const [
        TreePoint(110, 40),
        TreePoint(110, 10),
        TreePoint(1070, 10),
        TreePoint(1070, 40),
      ]);
      final second = _line('p2', const [
        TreePoint(110, 30),
        TreePoint(590, 30),
      ]);
      final index = TreeViewportIndex(_row(5, edges: [first, second]));
      final result = index.query(const Rect.fromLTWH(0, 0, 1200, 200));
      expect(result.edges, [first, second]);
      expect(() => result.edges.clear(), throwsUnsupportedError);
      expect(() => result.nodes.clear(), throwsUnsupportedError);
    });

    test('skips invalid and unrouted connectors', () {
      final index = TreeViewportIndex(
        _row(
          3,
          edges: [
            _line('p1', const []),
            _line('p2', const [TreePoint(0, 0), TreePoint(double.nan, 10)]),
          ],
        ),
      );
      expect(index.query(const Rect.fromLTWH(0, 0, 700, 250)).edges, isEmpty);
    });

    test('handles empty and off-canvas queries', () {
      final index = TreeViewportIndex(_row(120));
      for (final rect in [Rect.zero, const Rect.fromLTWH(-600, -400, 50, 40)]) {
        final visible = index.query(rect);
        expect(visible.nodes, isEmpty);
        expect(visible.edges, isEmpty);
      }
    });
  });

  group('Family tree viewport', () {
    testWidgets('brings a distant first card into an empty opening view', (
      tester,
    ) async {
      final layout = _shiftedRow();
      await tester.pumpWidget(_app(layout));
      await tester.pumpAndSettle();
      expect(tester.getCenter(_person('p0')), const Offset(240, 130));
      expect(_person('p99'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('resets to a visible card without overriding a supplied pan', (
      tester,
    ) async {
      final controller = _controller();
      final initial = Matrix4.translationValues(-4800, 0, 0);
      controller.value = initial;
      await tester.pumpWidget(_app(_shiftedRow(), controller: controller));
      await tester.pumpAndSettle();
      expect(controller.value, initial);
      expect(_person('p10'), findsOneWidget);
      expect(_person('p0'), findsNothing);

      controller.value = Matrix4.translationValues(-50000, 0, 0);
      await tester.pumpAndSettle();
      expect(find.byType(PersonNode), findsNothing);

      controller.value = Matrix4.identity();
      await tester.pumpAndSettle();
      expect(tester.getCenter(_person('p0')), const Offset(240, 130));
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the identity transform if a card is already visible', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_row(100), controller: controller));
      await tester.pumpAndSettle();
      expect(controller.value, Matrix4.identity());
      expect(tester.getCenter(_person('p0')), const Offset(110, 85));
    });

    testWidgets('keeps small trees on the original rendering path', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_row(8)));
      expect(find.byType(PersonNode), findsNWidgets(8));
      expect(_painter(tester).edges, hasLength(7));
    });

    testWidgets('limits mounted cards and painted edges for 1000 people', (
      tester,
    ) async {
      final layout = _row(1000);
      await tester.pumpWidget(_app(layout));
      await tester.pumpAndSettle();
      final count = find.byType(PersonNode).evaluate().length;
      final edges = _painter(tester).edges.length;
      expect(count, inInclusiveRange(2, 5));
      expect(edges, inInclusiveRange(1, 4));
      expect(_person('p0'), findsOneWidget);
      expect(_person('p999'), findsNothing);
      expect(
        tester.getSize(find.byKey(const ValueKey('family-tree-canvas'))),
        Size(layout.width, layout.height),
      );
      debugPrint(
        'Viewport: $count of 1000 cards mounted, '
        '$edges of 999 edges sent to the painter',
      );
    });

    testWidgets('updates cards on pan and restores them on reset', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_row(120), controller: controller));
      controller.value = Matrix4.translationValues(-2400, 0, 0);
      await tester.pumpAndSettle();
      expect(_person('p10'), findsOneWidget);
      expect(_person('p0'), findsNothing);
      controller.value = Matrix4.identity();
      await tester.pumpAndSettle();
      expect(_person('p0'), findsOneWidget);
      expect(_person('p10'), findsNothing);
    });

    testWidgets('reuses the buffered canvas on a small pan', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_row(120), controller: controller));
      await tester.pumpAndSettle();
      final canvas = find.byKey(const ValueKey('family-tree-canvas'));
      final first = tester.widget<SizedBox>(canvas);
      controller.value = Matrix4.translationValues(-20, 0, 0);
      await tester.pumpAndSettle();
      expect(tester.widget<SizedBox>(canvas), same(first));
    });

    testWidgets('zooming out and back changes the mounted set', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_row(120), controller: controller));
      await tester.pumpAndSettle();
      final initial = find.byType(PersonNode).evaluate().length;
      controller.value = Matrix4.diagonal3Values(0.25, 0.25, 1);
      await tester.pumpAndSettle();
      expect(find.byType(PersonNode).evaluate().length, greaterThan(initial));
      controller.value = Matrix4.identity();
      await tester.pumpAndSettle();
      expect(find.byType(PersonNode).evaluate().length, initial);
    });

    testWidgets(
      'keeps selection when the selected person leaves the viewport',
      (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          _app(_row(120), controller: controller, selected: 'p0'),
        );
        controller.value = Matrix4.translationValues(-2400, 0, 0);
        await tester.pumpAndSettle();
        expect(_person('p0'), findsNothing);
        expect(_painter(tester).selectedPersonId, 'p0');
        controller.value = Matrix4.identity();
        await tester.pumpAndSettle();
        expect(tester.widget<PersonNode>(_person('p0')).isSelected, isTrue);
      },
    );

    testWidgets('can tap a newly visible card and the background', (
      tester,
    ) async {
      final controller = _controller();
      String? tapped;
      var cleared = false;
      await tester.pumpWidget(
        _app(
          _row(120),
          controller: controller,
          onTap: (id) => tapped = id,
          onBackground: () => cleared = true,
        ),
      );
      controller.value = Matrix4.translationValues(-2400, 0, 0);
      await tester.pumpAndSettle();
      await tester.tap(_person('p10'));
      await tester.pumpAndSettle();
      expect(tapped, 'p10');
      expect(cleared, isFalse);
      await tester.tapAt(const Offset(220, 210));
      await tester.pumpAndSettle();
      expect(cleared, isTrue);
    });

    testWidgets('refreshes cached cards after a layout replacement', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_row(120)));
      await tester.pumpAndSettle();
      expect(_person('p0'), findsOneWidget);
      await tester.pumpWidget(_app(_row(120, prefix: 'r')));
      await tester.pumpAndSettle();
      expect(_person('p0'), findsNothing);
      expect(_person('r0'), findsOneWidget);
    });

    testWidgets('shows crossing lines even when neither card is mounted', (
      tester,
    ) async {
      final controller = _controller();
      final edge = _line('p119', const [
        TreePoint(110, 40),
        TreePoint(110, 20),
        TreePoint(28670, 20),
        TreePoint(28670, 40),
      ]);
      await tester.pumpWidget(
        _app(_row(120, edges: [edge]), controller: controller),
      );
      controller.value = Matrix4.translationValues(-4800, 0, 0);
      await tester.pumpAndSettle();
      expect(_person('p0'), findsNothing);
      expect(_person('p119'), findsNothing);
      expect(_painter(tester).edges, [edge]);
    });
  });
}
