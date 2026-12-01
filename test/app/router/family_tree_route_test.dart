import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/app/router/app_router.dart';
import 'package:famility/application/providers/family_graph_providers.dart';
import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/presentation/screens/activity_history_screen.dart';
import 'package:famility/presentation/screens/create_person_screen.dart';
import 'package:famility/presentation/screens/edit_person_screen.dart';
import 'package:famility/presentation/screens/family_home_screen.dart';
import 'package:famility/presentation/screens/family_tree_screen.dart';
import 'package:famility/presentation/screens/person_profile_screen.dart';

Future<void> pumpRoute(
  WidgetTester tester, {
  required Object? arguments,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        familyGraphProvider.overrideWith(
          (ref, familyId) async => FamilyGraph(
            familyId: familyId,
            people: const [],
            parentRelationships: const [],
            partnerRelationships: const [],
          ),
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context)
                      .pushNamed(AppRouter.familyTree, arguments: arguments);
                },
                child: const Text('Open Tree'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open Tree'));
  await tester.pumpAndSettle();
}

void main() {
  group('Family tree route', () {
    test('uses the expected route name', () {
      expect(AppRouter.familyTree, '/family/tree');
    });

    test('preserves route settings', () {
      const settings = RouteSettings(
        name: AppRouter.familyTree,
        arguments: 'family-1',
      );

      final route = AppRouter.onGenerateRoute(settings);

      expect(route, isA<MaterialPageRoute<dynamic>>());
      expect(route!.settings, same(settings));
    });

    testWidgets('opens the family tree screen', (tester) async {
      await pumpRoute(tester, arguments: 'family-1');

      expect(find.byType(FamilyTreeScreen), findsOneWidget);
      expect(find.text('Family Tree'), findsOneWidget);
      expect(find.text('Your family tree is empty'), findsOneWidget);
    });

    testWidgets('passes the correct family ID', (tester) async {
      await pumpRoute(tester, arguments: 'family-2');

      final screen = tester.widget<FamilyTreeScreen>(
        find.byType(FamilyTreeScreen),
      );

      expect(screen.familyId, 'family-2');
    });

    testWidgets('rejects missing family IDs', (tester) async {
      await pumpRoute(tester, arguments: null);

      expect(find.text('Invalid family ID.'), findsOneWidget);
      expect(find.byType(FamilyTreeScreen), findsNothing);
    });

    testWidgets('rejects empty family IDs', (tester) async {
      await pumpRoute(tester, arguments: '');

      expect(find.text('Invalid family ID.'), findsOneWidget);
    });

    testWidgets('rejects whitespace-only family IDs', (tester) async {
      await pumpRoute(tester, arguments: '   ');

      expect(find.text('Invalid family ID.'), findsOneWidget);
    });

    testWidgets('rejects invalid argument types', (tester) async {
      await pumpRoute(tester, arguments: 123);

      expect(find.text('Invalid family ID.'), findsOneWidget);
    });

    testWidgets('supports returning to the previous screen', (tester) async {
      await pumpRoute(tester, arguments: 'family-1');

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Open Tree'), findsOneWidget);
      expect(find.byType(FamilyTreeScreen), findsNothing);
    });
  });

  group('Existing route compatibility', () {
    test('preserves static routes', () {
      expect(AppRouter.routes.containsKey(AppRouter.home), isTrue);
      expect(AppRouter.routes.containsKey(AppRouter.createFamily), isTrue);
    });

    test('preserves the family home route', () {
      final route =
          AppRouter.onGenerateRoute(
                const RouteSettings(
                  name: AppRouter.family,
                  arguments: 'family-1',
                ),
              )!
              as MaterialPageRoute<dynamic>;

      expect(route.settings.arguments, 'family-1');
    });

    testWidgets('preserves existing screen builders', (tester) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      Widget buildRoute(String name, Object arguments) {
        final route =
            AppRouter.onGenerateRoute(
                  RouteSettings(name: name, arguments: arguments),
                )!
                as MaterialPageRoute<dynamic>;

        return route.builder(capturedContext);
      }

      expect(buildRoute(AppRouter.family, 'family-1'), isA<FamilyHomeScreen>());

      expect(
        buildRoute(AppRouter.createPerson, 'family-1'),
        isA<CreatePersonScreen>(),
      );

      expect(
        buildRoute(AppRouter.personProfile, 'person-1'),
        isA<PersonProfileScreen>(),
      );

      expect(
        buildRoute(AppRouter.editPerson, 'person-1'),
        isA<EditPersonScreen>(),
      );

      expect(
        buildRoute(AppRouter.activityHistory, 'family-1'),
        isA<ActivityHistoryScreen>(),
      );

      expect(
        buildRoute(
          AppRouter.personActivityHistory,
          const PersonHistoryArguments(
            personId: 'person-1',
            personName: 'Test Person',
          ),
        ),
        isA<ActivityHistoryScreen>(),
      );
    });

    test('returns null for unregistered routes', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: '/unknown-route'),
      );

      expect(route, isNull);
    });
  });
}
