import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/app/router/app_router.dart';
import 'package:famility/application/providers/family_graph_providers.dart';
import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/presentation/screens/family_tree_screen.dart';
import 'package:famility/presentation/widgets/family_tree/family_tree_view.dart';
import 'package:famility/presentation/widgets/family_tree/person_node.dart';

import '../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

FamilyGraph createGraph() {
  return fixtures.graph(
    people: [
      fixtures.person('p1'),
      fixtures.person('p2'),
      fixtures.person('p3'),
    ],
    parents: [fixtures.parent('p1', 'p3'), fixtures.parent('p2', 'p3')],
    partners: [fixtures.partner('p1', 'p2')],
  );
}

Finder findPerson(String personId) {
  return find.byKey(ValueKey('tree-person-$personId'));
}

Future<void> pumpScreen(
  WidgetTester tester, {
  required Future<FamilyGraph> Function() loadGraph,
  bool settle = true,
  RouteFactory? onGenerateRoute,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        familyGraphProvider('family-1').overrideWith((ref) => loadGraph()),
      ],
      child: MaterialApp(
        theme: theme,
        onGenerateRoute: onGenerateRoute,
        home: const FamilyTreeScreen(familyId: 'family-1'),
      ),
    ),
  );

  if (settle) {
    await tester.pumpAndSettle();
  }
}

Route<dynamic> createTestRoute(RouteSettings settings) {
  return MaterialPageRoute(
    settings: settings,
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Return to tree'),
        ),
      ),
    ),
  );
}

void main() {
  group('FamilyTreeScreen', () {
    testWidgets('displays the screen title', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      expect(find.text('Family Tree'), findsOneWidget);
    });

    testWidgets('displays a loading indicator', (tester) async {
      final completer = Completer<FamilyGraph>();

      await pumpScreen(
        tester,
        loadGraph: () => completer.future,
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(createGraph());

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);

      expect(find.byType(FamilyTreeView), findsOneWidget);
    });

    testWidgets('renders people from the graph', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      expect(find.byType(PersonNode), findsNWidgets(3));
    });

    testWidgets('displays family statistics', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      expect(find.text('People'), findsOneWidget);
      expect(find.text('Relationships'), findsOneWidget);
      expect(find.text('Generations'), findsOneWidget);

      expect(find.text('3'), findsNWidgets(2));
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('displays an empty family', (tester) async {
      await pumpScreen(tester, loadGraph: () async => fixtures.graph());

      expect(find.text('Your family tree is empty'), findsOneWidget);

      expect(find.text('Add First Person'), findsOneWidget);

      expect(find.byType(PersonNode), findsNothing);
    });

    testWidgets('displays a loading error', (tester) async {
      await pumpScreen(
        tester,
        loadGraph: () async {
          throw StateError('Database unavailable');
        },
      );

      expect(find.text('Unable to load family tree'), findsOneWidget);

      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('recovers after retrying an error', (tester) async {
      var shouldFail = true;

      await pumpScreen(
        tester,
        loadGraph: () async {
          if (shouldFail) {
            throw StateError('Database unavailable');
          }

          return createGraph();
        },
      );

      shouldFail = false;

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(PersonNode), findsNWidgets(3));

      expect(find.text('Unable to load family tree'), findsNothing);
    });

    testWidgets('refreshes family data', (tester) async {
      var count = 1;

      await pumpScreen(
        tester,
        loadGraph: () async {
          return fixtures.graph(
            people: List.generate(count, (index) => fixtures.person('p$index')),
          );
        },
      );

      expect(find.byType(PersonNode), findsOneWidget);

      count = 3;

      await tester.tap(find.byTooltip('Refresh family tree'));

      await tester.pumpAndSettle();

      expect(find.byType(PersonNode), findsNWidgets(3));
    });

    testWidgets('selects a person', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      await tester.tap(findPerson('p1'));
      await tester.pumpAndSettle();

      final node = tester.widget<PersonNode>(findPerson('p1'));

      expect(node.isSelected, isTrue);

      expect(find.text('View Profile'), findsOneWidget);

      expect(find.text('2 relationships'), findsOneWidget);
    });

    testWidgets('changes selected person', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      await tester.tap(findPerson('p1'));
      await tester.pumpAndSettle();

      await tester.tap(findPerson('p2'));
      await tester.pumpAndSettle();

      expect(tester.widget<PersonNode>(findPerson('p1')).isSelected, isFalse);

      expect(tester.widget<PersonNode>(findPerson('p2')).isSelected, isTrue);
    });

    testWidgets('clears selection using close button', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      await tester.tap(findPerson('p1'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear selection'));

      await tester.pumpAndSettle();

      expect(find.text('View Profile'), findsNothing);

      expect(tester.widget<PersonNode>(findPerson('p1')).isSelected, isFalse);
    });

    testWidgets('clears selection on background tap', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      await tester.tap(findPerson('p1'));
      await tester.pumpAndSettle();

      final origin = tester.getTopLeft(
        find.byKey(const ValueKey('family-tree-canvas')),
      );

      await tester.tapAt(origin + const Offset(10, 10));

      await tester.pumpAndSettle();

      expect(find.text('View Profile'), findsNothing);
    });

    testWidgets('opens the selected person profile', (tester) async {
      RouteSettings? openedRoute;

      await pumpScreen(
        tester,
        loadGraph: () async => createGraph(),
        onGenerateRoute: (settings) {
          openedRoute = settings;
          return createTestRoute(settings);
        },
      );

      await tester.tap(findPerson('p2'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View Profile'));
      await tester.pumpAndSettle();

      expect(openedRoute?.name, AppRouter.personProfile);

      expect(openedRoute?.arguments, 'p2');

      await tester.tap(find.text('Return to tree'));

      await tester.pumpAndSettle();
    });

    testWidgets('refreshes after returning from profile', (tester) async {
      var fetchCount = 0;

      await pumpScreen(
        tester,
        loadGraph: () async {
          fetchCount++;
          return createGraph();
        },
        onGenerateRoute: createTestRoute,
      );

      expect(fetchCount, 1);

      await tester.tap(findPerson('p1'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View Profile'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Return to tree'));

      await tester.pumpAndSettle();

      expect(fetchCount, 2);
    });

    testWidgets('opens person creation', (tester) async {
      RouteSettings? openedRoute;

      await pumpScreen(
        tester,
        loadGraph: () async => fixtures.graph(),
        onGenerateRoute: (settings) {
          openedRoute = settings;
          return createTestRoute(settings);
        },
      );

      await tester.tap(find.text('Add First Person'));

      await tester.pumpAndSettle();

      expect(openedRoute?.name, AppRouter.createPerson);

      expect(openedRoute?.arguments, 'family-1');

      await tester.tap(find.text('Return to tree'));

      await tester.pumpAndSettle();
    });

    testWidgets('displays unresolved ancestry warning', (tester) async {
      await pumpScreen(
        tester,
        loadGraph: () async {
          return fixtures.graph(
            people: [fixtures.person('p1'), fixtures.person('p2')],
            parents: [fixtures.parent('p1', 'p2'), fixtures.parent('p2', 'p1')],
          );
        },
      );

      expect(
        find.textContaining('Unresolved ancestry for 2 people'),
        findsOneWidget,
      );
    });

    testWidgets('hides selection after person deletion', (tester) async {
      var deleted = false;

      await pumpScreen(
        tester,
        loadGraph: () async {
          return fixtures.graph(
            people: [
              if (!deleted) fixtures.person('p1'),
              fixtures.person('p2'),
            ],
          );
        },
      );

      await tester.tap(findPerson('p1'));
      await tester.pumpAndSettle();

      expect(find.text('View Profile'), findsOneWidget);

      deleted = true;

      await tester.tap(find.byTooltip('Refresh family tree'));

      await tester.pumpAndSettle();

      expect(findPerson('p1'), findsNothing);

      expect(find.text('View Profile'), findsNothing);
    });

    testWidgets('resets the viewport', (tester) async {
      await pumpScreen(tester, loadGraph: () async => createGraph());

      final view = tester.widget<FamilyTreeView>(find.byType(FamilyTreeView));

      final controller = view.transformationController!;

      controller.value = Matrix4.diagonal3Values(2, 2, 1);

      await tester.pump();

      await tester.tap(find.byTooltip('Reset viewport'));

      await tester.pumpAndSettle();

      expect(controller.value, Matrix4.identity());
    });

    testWidgets('supports dark mode', (tester) async {
      await pumpScreen(
        tester,
        loadGraph: () async => createGraph(),
        theme: ThemeData.dark(),
      );

      final context = tester.element(find.byType(FamilyTreeView));

      expect(Theme.of(context).brightness, Brightness.dark);

      expect(tester.takeException(), isNull);
    });
  });
}
