import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/tree_layout/tree_layout.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';
import 'package:famility/presentation/widgets/family_tree/family_tree_view.dart';
import 'package:famility/presentation/widgets/family_tree/person_node.dart';
import 'package:famility/presentation/widgets/family_tree/relationship_painter.dart';

import '../../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

TreeLayout createLayout() {
  return const TreeLayoutEngine().layout(
    fixtures.graph(
      people: [
        fixtures.person('p1'),
        fixtures.person('p2'),
        fixtures.person('p3'),
      ],
      parents: [fixtures.parent('p1', 'p3'), fixtures.parent('p2', 'p3')],
      partners: [fixtures.partner('p1', 'p2')],
    ),
  );
}

Finder findPerson(String personId) {
  return find.byKey(ValueKey('tree-person-$personId'));
}

Finder findCanvas() {
  return find.byKey(const ValueKey('family-tree-canvas'));
}

Finder findRelationshipPainter() {
  return find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is RelationshipPainter,
  );
}

Future<void> pumpTree(
  WidgetTester tester, {
  required TreeLayout layout,
  String? selectedPersonId,
  ValueChanged<String>? onPersonTap,
  VoidCallback? onBackgroundTap,
  TransformationController? controller,
  double minScale = 0.1,
  double maxScale = 3,
  bool panEnabled = true,
  bool scaleEnabled = true,
  bool dimUnrelatedEdges = true,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: FamilyTreeView(
          layout: layout,
          selectedPersonId: selectedPersonId,
          onPersonTap: onPersonTap,
          onBackgroundTap: onBackgroundTap,
          transformationController: controller,
          minScale: minScale,
          maxScale: maxScale,
          panEnabled: panEnabled,
          scaleEnabled: scaleEnabled,
          dimUnrelatedEdges: dimUnrelatedEdges,
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  group('FamilyTreeView', () {
    testWidgets('displays an empty tree message', (tester) async {
      await pumpTree(tester, layout: TreeLayout.empty('family-1'));

      expect(find.text('Your family tree is empty'), findsOneWidget);

      expect(find.byType(PersonNode), findsNothing);

      expect(find.byType(InteractiveViewer), findsNothing);
    });

    testWidgets('renders every person in the layout', (tester) async {
      final layout = createLayout();

      await pumpTree(tester, layout: layout);

      expect(find.byType(PersonNode), findsNWidgets(layout.nodeCount));

      for (final node in layout.nodes) {
        expect(findPerson(node.id), findsOneWidget);
      }
    });

    testWidgets('renders the relationship painter', (tester) async {
      final layout = createLayout();

      await pumpTree(tester, layout: layout);

      final finder = findRelationshipPainter();

      expect(finder, findsOneWidget);

      final customPaint = tester.widget<CustomPaint>(finder);

      final painter = customPaint.painter! as RelationshipPainter;

      expect(painter.edges.length, layout.edgeCount);
    });

    testWidgets('uses the calculated canvas dimensions', (tester) async {
      final layout = createLayout();

      await pumpTree(tester, layout: layout);

      expect(tester.getSize(findCanvas()), Size(layout.width, layout.height));
    });

    testWidgets('positions every person correctly', (tester) async {
      final layout = createLayout();

      await pumpTree(tester, layout: layout);

      for (final node in layout.nodes) {
        final positioned = tester.widget<Positioned>(
          find.byKey(ValueKey('tree-position-${node.id}')),
        );

        expect(positioned.left, node.left);
        expect(positioned.top, node.top);
        expect(positioned.width, node.width);
        expect(positioned.height, node.height);
      }
    });

    testWidgets('highlights the selected person', (tester) async {
      await pumpTree(tester, layout: createLayout(), selectedPersonId: 'p2');

      final selected = tester.widget<PersonNode>(findPerson('p2'));

      final unselected = tester.widget<PersonNode>(findPerson('p1'));

      expect(selected.isSelected, isTrue);
      expect(unselected.isSelected, isFalse);
    });

    testWidgets('passes selection to the painter', (tester) async {
      await pumpTree(tester, layout: createLayout(), selectedPersonId: 'p1');

      final customPaint = tester.widget<CustomPaint>(findRelationshipPainter());

      final painter = customPaint.painter! as RelationshipPainter;

      expect(painter.selectedPersonId, 'p1');
    });

    testWidgets('ignores invalid selected person IDs', (tester) async {
      await pumpTree(
        tester,
        layout: createLayout(),
        selectedPersonId: 'missing',
      );

      final nodes = tester.widgetList<PersonNode>(find.byType(PersonNode));

      expect(nodes.every((node) => !node.isSelected), isTrue);

      final customPaint = tester.widget<CustomPaint>(findRelationshipPainter());

      final painter = customPaint.painter! as RelationshipPainter;

      expect(painter.selectedPersonId, isNull);
    });

    testWidgets('returns the tapped person ID', (tester) async {
      String? tappedPersonId;

      await pumpTree(
        tester,
        layout: createLayout(),
        onPersonTap: (personId) {
          tappedPersonId = personId;
        },
      );

      await tester.tap(findPerson('p2'));

      await tester.pumpAndSettle();

      expect(tappedPersonId, 'p2');
    });

    testWidgets('supports background tap callbacks', (tester) async {
      var tapCount = 0;

      await pumpTree(
        tester,
        layout: createLayout(),
        onBackgroundTap: () => tapCount++,
      );

      final origin = tester.getTopLeft(findCanvas());

      await tester.tapAt(origin + const Offset(10, 10));

      await tester.pumpAndSettle();

      expect(tapCount, 1);
    });

    testWidgets('does not trigger background tap '
        'when a person is tapped', (tester) async {
      var backgroundTaps = 0;
      var personTaps = 0;

      await pumpTree(
        tester,
        layout: createLayout(),
        onBackgroundTap: () => backgroundTaps++,
        onPersonTap: (_) => personTaps++,
      );

      await tester.tap(findPerson('p1'));

      await tester.pumpAndSettle();

      expect(personTaps, 1);
      expect(backgroundTaps, 0);
    });

    testWidgets('uses default zoom configuration', (tester) async {
      await pumpTree(tester, layout: createLayout());

      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );

      expect(viewer.minScale, 0.1);
      expect(viewer.maxScale, 3);
      expect(viewer.panEnabled, isTrue);
      expect(viewer.scaleEnabled, isTrue);
      expect(viewer.constrained, isFalse);
    });

    testWidgets('supports custom zoom limits', (tester) async {
      await pumpTree(
        tester,
        layout: createLayout(),
        minScale: 0.25,
        maxScale: 5,
      );

      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );

      expect(viewer.minScale, 0.25);
      expect(viewer.maxScale, 5);
    });

    testWidgets('supports disabling zoom and pan', (tester) async {
      await pumpTree(
        tester,
        layout: createLayout(),
        panEnabled: false,
        scaleEnabled: false,
      );

      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );

      expect(viewer.panEnabled, isFalse);
      expect(viewer.scaleEnabled, isFalse);
    });

    testWidgets('accepts an external controller', (tester) async {
      final controller = TransformationController();

      try {
        await pumpTree(tester, layout: createLayout(), controller: controller);

        final viewer = tester.widget<InteractiveViewer>(
          find.byType(InteractiveViewer),
        );

        expect(viewer.transformationController, same(controller));

        controller.value = Matrix4.diagonal3Values(0.5, 0.5, 1);

        await tester.pump();

        expect(controller.value.getMaxScaleOnAxis(), 1);

        expect(controller.value.entry(0, 0), 0.5);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());

        controller.dispose();
      }
    });

    testWidgets('passes dimming configuration', (tester) async {
      await pumpTree(tester, layout: createLayout(), dimUnrelatedEdges: false);

      final customPaint = tester.widget<CustomPaint>(findRelationshipPainter());

      final painter = customPaint.painter! as RelationshipPainter;

      expect(painter.dimUnrelatedEdges, isFalse);
    });

    testWidgets('displays unresolved ancestry warnings', (tester) async {
      final layout = const TreeLayoutEngine().layout(
        fixtures.graph(
          people: [fixtures.person('p1'), fixtures.person('p2')],
          parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p1')],
        ),
      );

      await pumpTree(tester, layout: layout);

      final nodes = tester.widgetList<PersonNode>(find.byType(PersonNode));

      expect(nodes.every((node) => node.isUnresolved), isTrue);

      expect(find.byIcon(Icons.warning_amber_rounded), findsNWidgets(2));
    });

    testWidgets('supports dark mode', (tester) async {
      await pumpTree(tester, layout: createLayout(), theme: ThemeData.dark());

      final customPaint = tester.widget<CustomPaint>(findRelationshipPainter());

      final painter = customPaint.painter! as RelationshipPainter;

      expect(painter.colors.brightness, Brightness.dark);

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders a large family without overflow', (tester) async {
      final layout = const TreeLayoutEngine().layout(
        fixtures.graph(
          people: List.generate(100, (index) => fixtures.person('p$index')),
          parents: [
            for (var i = 1; i < 100; i++)
              fixtures.parent('p${(i - 1) ~/ 2}', 'p$i'),
          ],
        ),
      );

      await pumpTree(tester, layout: layout);

      await _verifyLargeTreeViewport(tester);

      expect(tester.takeException(), isNull);
    });
  });
}

Future<void> _verifyLargeTreeViewport(WidgetTester tester) async {
  // Exercise the complete layout through the viewport.
  await tester.pumpAndSettle();
  final largeTree = tester.widget<FamilyTreeView>(find.byType(FamilyTreeView));
  final viewerFinder = find.byType(InteractiveViewer);
  final viewer = tester.widget<InteractiveViewer>(viewerFinder);
  final camera = viewer.transformationController!;
  final opening = camera.value;
  final window = tester.getRect(viewerFinder);
  final cards = find.byType(PersonNode);
  final peopleInTree = largeTree.layout.nodes;
  expect(peopleInTree, hasLength(100));
  expect(peopleInTree.map((node) => node.id).toSet(), hasLength(100));
  expect(cards.evaluate(), isNotEmpty);
  expect(cards.evaluate().length, lessThan(100));
  expect(
    List.generate(
      cards.evaluate().length,
      (i) => tester.getRect(cards.at(i)),
    ).any(window.overlaps),
    isTrue,
    reason: 'At least one person must be visible on opening.',
  );
  expect(tester.takeException(), isNull);

  // Visit every card without requiring the other 99 to stay mounted.
  for (final person in peopleInTree) {
    camera.value = Matrix4.translationValues(
      window.width / 2 - person.center.x,
      window.height / 2 - person.center.y,
      0,
    );
    await tester.pumpAndSettle();
    final card = find.byKey(ValueKey('tree-person-${person.id}'));
    expect(card, findsOneWidget);
    expect(
      window.contains(tester.getCenter(card)),
      isTrue,
      reason: 'Could not bring ${person.id} into the viewport.',
    );
    expect(tester.takeException(), isNull);
  }
  camera.value = opening;
  await tester.pumpAndSettle();
}
