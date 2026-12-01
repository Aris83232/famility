import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/presentation/widgets/family_tree/relationship_legend.dart';
import 'package:famility/presentation/widgets/family_tree/relationship_style.dart';

import '../../screens/family_tree_screen_test.dart' as screen;

Future<void> pumpLegend(WidgetTester tester, {ThemeData? theme}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => RelationshipLegend.show(context),
              child: const Text('Open Legend'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open Legend'));
  await tester.pumpAndSettle();
}

RelationshipLegendLinePainter sample(WidgetTester tester, String label) {
  final widget = tester.widget<CustomPaint>(
    find.byKey(ValueKey('legend-sample-$label')),
  );

  return widget.painter! as RelationshipLegendLinePainter;
}

void expectSameStyle(RelationshipStyle actual, RelationshipStyle expected) {
  expect(actual.color, expected.color);
  expect(actual.strokeWidth, expected.strokeWidth);
  expect(actual.dashLength, expected.dashLength);
  expect(actual.gapLength, expected.gapLength);
}

void main() {
  group('RelationshipLegend', () {
    testWidgets('opens the relationship legend', (tester) async {
      await pumpLegend(tester);

      expect(find.text('Relationship Legend'), findsOneWidget);
      expect(find.byType(RelationshipLegend), findsOneWidget);
    });

    testWidgets('displays parental relationship types', (tester) async {
      await pumpLegend(tester);

      for (final label in [
        'Biological parent',
        'Adoptive parent',
        'Stepparent',
        'Unknown parent type',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('displays partner relationship categories', (tester) async {
      await pumpLegend(tester);

      for (final label in [
        'Marriage / Partnership',
        'Engaged',
        'Separated / Divorced / Widowed / Ended',
        'Unknown partner type',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('uses eight line samples', (tester) async {
      await pumpLegend(tester);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.painter is RelationshipLegendLinePainter,
        ),
        findsNWidgets(8),
      );
    });

    testWidgets('matches all parental relationship styles', (tester) async {
      await pumpLegend(tester);

      final colors = Theme.of(tester.element(find.byType(RelationshipLegend)))
          .colorScheme;

      const labels = {
        ParentRelationshipType.biological: 'Biological parent',
        ParentRelationshipType.adoptive: 'Adoptive parent',
        ParentRelationshipType.step: 'Stepparent',
        ParentRelationshipType.unknown: 'Unknown parent type',
      };

      for (final entry in labels.entries) {
        expectSameStyle(
          sample(tester, entry.value).style,
          RelationshipStyle.forParent(entry.key, colors),
        );
      }
    });

    testWidgets('matches all partner relationship styles', (tester) async {
      await pumpLegend(tester);

      final colors = Theme.of(tester.element(find.byType(RelationshipLegend)))
          .colorScheme;

      const labels = {
        PartnerRelationshipType.marriage: 'Marriage / Partnership',
        PartnerRelationshipType.partnership: 'Marriage / Partnership',
        PartnerRelationshipType.engaged: 'Engaged',
        PartnerRelationshipType.separated:
            'Separated / Divorced / Widowed / Ended',
        PartnerRelationshipType.divorced:
            'Separated / Divorced / Widowed / Ended',
        PartnerRelationshipType.widowed:
            'Separated / Divorced / Widowed / Ended',
        PartnerRelationshipType.ended: 'Separated / Divorced / Widowed / Ended',
        PartnerRelationshipType.unknown: 'Unknown partner type',
      };

      for (final entry in labels.entries) {
        expectSameStyle(
          sample(tester, entry.value).style,
          RelationshipStyle.forPartner(entry.key, colors),
        );
      }
    });

    testWidgets('uses theme-aware dark colors', (tester) async {
      await pumpLegend(tester, theme: ThemeData.dark());

      final colors = Theme.of(tester.element(find.byType(RelationshipLegend)))
          .colorScheme;

      expect(colors.brightness, Brightness.dark);

      expectSameStyle(
        sample(tester, 'Adoptive parent').style,
        RelationshipStyle.forParent(ParentRelationshipType.adoptive, colors),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('explains multiple parental relationships', (tester) async {
      await pumpLegend(tester);

      expect(
        find.textContaining(
          'A person may have multiple parental relationships.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('closes the legend', (tester) async {
      await pumpLegend(tester);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(RelationshipLegend), findsNothing);
    });

    testWidgets('supports compact mobile dimensions', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpLegend(tester);

      expect(find.byType(SingleChildScrollView), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Unknown partner type'));

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('RelationshipLegendLinePainter', () {
    final colors = ColorScheme.fromSeed(seedColor: Colors.blue);

    test('paints every parental line style', () {
      for (final type in ParentRelationshipType.values) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);

        final painter = RelationshipLegendLinePainter(
          RelationshipStyle.forParent(type, colors),
        );

        try {
          painter.paint(canvas, const Size(56, 20));
        } finally {
          recorder.endRecording().dispose();
        }
      }
    });

    test('paints every partner line style', () {
      for (final type in PartnerRelationshipType.values) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);

        final painter = RelationshipLegendLinePainter(
          RelationshipStyle.forPartner(type, colors),
        );

        try {
          painter.paint(canvas, const Size(56, 20));
        } finally {
          recorder.endRecording().dispose();
        }
      }
    });

    test('handles empty drawing dimensions', () {
      final recorder = ui.PictureRecorder();

      final painter = RelationshipLegendLinePainter(
        RelationshipStyle.forParent(ParentRelationshipType.biological, colors),
      );

      try {
        expect(
          () => painter.paint(Canvas(recorder), Size.zero),
          returnsNormally,
        );
      } finally {
        recorder.endRecording().dispose();
      }
    });

    test('does not repaint identical styles', () {
      final first = RelationshipLegendLinePainter(
        RelationshipStyle.forParent(ParentRelationshipType.adoptive, colors),
      );

      final second = RelationshipLegendLinePainter(
        RelationshipStyle.forParent(ParentRelationshipType.adoptive, colors),
      );

      expect(second.shouldRepaint(first), isFalse);
    });

    test('repaints changed styles', () {
      final first = RelationshipLegendLinePainter(
        RelationshipStyle.forParent(ParentRelationshipType.biological, colors),
      );

      final second = RelationshipLegendLinePainter(
        RelationshipStyle.forParent(ParentRelationshipType.adoptive, colors),
      );

      expect(second.shouldRepaint(first), isTrue);
    });
  });

  group('FamilyTreeScreen legend integration', () {
    testWidgets('opens legend from the tree toolbar', (tester) async {
      await screen.pumpScreen(
        tester,
        loadGraph: () async => screen.createGraph(),
      );

      await tester.tap(find.byTooltip('Relationship legend'));
      await tester.pumpAndSettle();

      expect(find.byType(RelationshipLegend), findsOneWidget);
    });

    testWidgets('preserves selected person after closing legend', (
      tester,
    ) async {
      await screen.pumpScreen(
        tester,
        loadGraph: () async => screen.createGraph(),
      );

      await tester.tap(screen.findPerson('p1'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Relationship legend'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.text('View Profile'), findsOneWidget);
      expect(find.text('2 relationships'), findsOneWidget);
    });

    testWidgets('does not reload graph when using legend', (tester) async {
      var fetchCount = 0;

      await screen.pumpScreen(
        tester,
        loadGraph: () async {
          fetchCount++;
          return screen.createGraph();
        },
      );

      expect(fetchCount, 1);

      await tester.tap(find.byTooltip('Relationship legend'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(fetchCount, 1);
    });
  });
}
