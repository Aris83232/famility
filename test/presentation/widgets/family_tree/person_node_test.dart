import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/tree_layout/tree_node.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';
import 'package:famility/presentation/widgets/family_tree/person_node.dart';

final now = DateTime.utc(2026, 1, 1);

TreeNode createNode({
  String? name = 'Ahmed Khan',
  double width = 180,
  double height = 90,
}) {
  return TreeNode(
    person: Person(
      id: 'person-1',
      familyId: 'family-1',
      firstName: name,
      createdAt: now,
      updatedAt: now,
    ),
    generation: 0,
    position: TreePoint.zero,
    width: width,
    height: height,
  );
}

Future<void> pumpNode(
  WidgetTester tester, {
  required TreeNode node,
  bool isSelected = false,
  bool isUnresolved = false,
  VoidCallback? onTap,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Center(
          child: PersonNode(
            node: node,
            isSelected: isSelected,
            isUnresolved: isUnresolved,
            onTap: onTap,
          ),
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  group('PersonNode', () {
    testWidgets('displays the person name', (tester) async {
      await pumpNode(tester, node: createNode());

      expect(find.text('Ahmed Khan'), findsOneWidget);
    });

    testWidgets('displays the person initial', (tester) async {
      await pumpNode(tester, node: createNode());

      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('displays missing date information', (tester) async {
      await pumpNode(tester, node: createNode());

      expect(find.text('Dates not recorded'), findsOneWidget);
    });

    testWidgets('supports unknown people', (tester) async {
      await pumpNode(tester, node: createNode(name: null));

      expect(find.text('Unknown person'), findsOneWidget);

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('uses the configured dimensions', (tester) async {
      await pumpNode(tester, node: createNode(width: 220, height: 110));

      expect(tester.getSize(find.byType(PersonNode)), const Size(220, 110));
    });

    testWidgets('invokes the tap callback', (tester) async {
      var tapCount = 0;

      await pumpNode(tester, node: createNode(), onTap: () => tapCount++);

      await tester.tap(find.byType(PersonNode));

      await tester.pumpAndSettle();

      expect(tapCount, 1);
    });

    testWidgets('supports selected styling', (tester) async {
      await pumpNode(tester, node: createNode(), isSelected: true);

      final materialFinder = find.descendant(
        of: find.byType(PersonNode),
        matching: find.byType(Material),
      );

      final material = tester.widget<Material>(materialFinder.first);

      final context = tester.element(find.byType(PersonNode));

      expect(material.color, Theme.of(context).colorScheme.primaryContainer);

      expect(material.elevation, 3);
    });

    testWidgets('displays unresolved ancestry warning', (tester) async {
      await pumpNode(tester, node: createNode(), isUnresolved: true);

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('hides warning for resolved people', (tester) async {
      await pumpNode(tester, node: createNode());

      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    });

    testWidgets('handles long names without overflow', (tester) async {
      await pumpNode(
        tester,
        node: createNode(
          name:
              'A very long person name with multiple '
              'middle names and surnames',
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('supports compact node dimensions', (tester) async {
      await pumpNode(tester, node: createNode(width: 100, height: 40));

      expect(tester.getSize(find.byType(PersonNode)), const Size(100, 40));

      expect(find.byType(CircleAvatar), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('supports dark mode', (tester) async {
      await pumpNode(tester, node: createNode(), theme: ThemeData.dark());

      final context = tester.element(find.byType(PersonNode));

      expect(Theme.of(context).brightness, Brightness.dark);

      expect(tester.takeException(), isNull);
    });

    testWidgets('exposes accessibility information', (tester) async {
      final semantics = tester.ensureSemantics();

      try {
        await pumpNode(tester, node: createNode(), isUnresolved: true);

        expect(
          find.bySemanticsLabel(
            'Ahmed Khan, Dates not recorded, '
            'Unresolved ancestry',
          ),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    });
  });
}
