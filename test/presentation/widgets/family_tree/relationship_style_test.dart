import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/tree_edge.dart';
import 'package:famility/presentation/widgets/family_tree/relationship_style.dart';

import '../../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

void main() {
  final colors = ColorScheme.fromSeed(seedColor: Colors.blue);

  group('RelationshipStyle', () {
    test('biological relationships use solid lines', () {
      final style = RelationshipStyle.forParent(
        ParentRelationshipType.biological,
        colors,
      );

      expect(style.isDashed, isFalse);
      expect(style.strokeWidth, 2);
    });

    test('adoptive relationships use dashed lines', () {
      final style = RelationshipStyle.forParent(
        ParentRelationshipType.adoptive,
        colors,
      );

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 7);
      expect(style.gapLength, 4);
    });

    test('step relationships use short dashes', () {
      final style = RelationshipStyle.forParent(
        ParentRelationshipType.step,
        colors,
      );

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 3);
    });

    test('unknown parent relationships use dotted lines', () {
      final style = RelationshipStyle.forParent(
        ParentRelationshipType.unknown,
        colors,
      );

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 2);
    });

    test('marriages use solid partner lines', () {
      final style = RelationshipStyle.forPartner(
        PartnerRelationshipType.marriage,
        colors,
      );

      expect(style.isDashed, isFalse);
      expect(style.strokeWidth, 2.5);
    });

    test('partnerships use solid lines', () {
      final style = RelationshipStyle.forPartner(
        PartnerRelationshipType.partnership,
        colors,
      );

      expect(style.isDashed, isFalse);
    });

    test('engagements use long dashes', () {
      final style = RelationshipStyle.forPartner(
        PartnerRelationshipType.engaged,
        colors,
      );

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 8);
    });

    test('former partnerships use dashed lines', () {
      const types = [
        PartnerRelationshipType.separated,
        PartnerRelationshipType.divorced,
        PartnerRelationshipType.widowed,
        PartnerRelationshipType.ended,
      ];

      for (final type in types) {
        final style = RelationshipStyle.forPartner(type, colors);

        expect(style.isDashed, isTrue);
        expect(style.dashLength, 3);
        expect(style.gapLength, 5);
      }
    });

    test('unknown partnerships use dotted lines', () {
      final style = RelationshipStyle.forPartner(
        PartnerRelationshipType.unknown,
        colors,
      );

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 2);
    });

    test('resolves style from parent edge metadata', () {
      final edge = TreeEdge.parentChild(
        relationship: fixtures.parent(
          'p1',
          'p2',
          type: ParentRelationshipType.adoptive,
        ),
      );

      final style = RelationshipStyle.forEdge(edge, colors);

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 7);
    });

    test('resolves style from partner edge metadata', () {
      final edge = TreeEdge.partner(
        relationship: fixtures.partner(
          'p1',
          'p2',
          type: PartnerRelationshipType.divorced,
        ),
      );

      final style = RelationshipStyle.forEdge(edge, colors);

      expect(style.isDashed, isTrue);
      expect(style.dashLength, 3);
    });

    test('supports dark theme colors', () {
      final darkColors = ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      );

      final lightStyle = RelationshipStyle.forParent(
        ParentRelationshipType.adoptive,
        colors,
      );

      final darkStyle = RelationshipStyle.forParent(
        ParentRelationshipType.adoptive,
        darkColors,
      );

      expect(lightStyle.color, isNot(darkStyle.color));

      expect(lightStyle.dashLength, darkStyle.dashLength);
    });

    test('copyWith preserves unchanged properties', () {
      const original = RelationshipStyle(
        color: Colors.blue,
        strokeWidth: 2,
        dashLength: 7,
        gapLength: 4,
      );

      final updated = original.copyWith(strokeWidth: 3);

      expect(updated.color, original.color);
      expect(updated.strokeWidth, 3);
      expect(updated.dashLength, 7);
      expect(updated.gapLength, 4);
      expect(original.strokeWidth, 2);
    });
  });
}
