import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/family_grouping_resolver.dart';

import 'generation_resolver_test.dart' as fixtures;

void main() {
  const resolver = FamilyGroupingResolver();

  group('Partner grouping', () {
    test('returns no groups for an empty graph', () {
      expect(resolver.resolvePartnerGroups(fixtures.graph()), isEmpty);
    });

    test('ignores isolated people', () {
      final graph = fixtures.graph(people: [fixtures.person('a')]);

      expect(resolver.resolvePartnerGroups(graph), isEmpty);
    });

    test('groups a married couple', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b')],
      );

      final groups = resolver.resolvePartnerGroups(graph);

      expect(groups, hasLength(1));
      expect(groups.single.personIds, ['a', 'b']);
      expect(groups.single.relationshipCount, 1);
    });

    test('normalizes reversed partner direction', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('b', 'a')],
      );

      final group = resolver.resolvePartnerGroups(graph).single;

      expect(group.firstPersonId, 'a');
      expect(group.secondPersonId, 'b');
    });

    test('supports multiple partners', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('a'),
          fixtures.person('b'),
          fixtures.person('c'),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
      );

      final groups = resolver.resolvePartnerGroups(graph);

      expect(groups, hasLength(2));
      expect(groups.every((group) => group.containsPerson('a')), isTrue);
    });

    test('preserves former partner status', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [
          fixtures.partner('a', 'b', type: PartnerRelationshipType.divorced),
        ],
      );

      final group = resolver.resolvePartnerGroups(graph).single;

      expect(group.relationships.single.type, PartnerRelationshipType.divorced);
    });

    test('groups multiple records for the same pair', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('b', 'a')],
      );

      final groups = resolver.resolvePartnerGroups(graph);

      expect(groups, hasLength(1));
      expect(groups.single.relationshipCount, 2);
    });

    test('provides partner lookup helpers', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b')],
      );

      final group = resolver.resolvePartnerGroups(graph).single;

      expect(group.containsPerson('a'), isTrue);
      expect(group.containsPerson('c'), isFalse);
      expect(group.otherPersonId('a'), 'b');
      expect(group.otherPersonId('b'), 'a');
      expect(group.otherPersonId('c'), isNull);
    });

    test('ignores deleted partner relationships', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [
          PartnerRelationship(
            id: 'deleted',
            familyId: 'family-1',
            personAId: 'a',
            personBId: 'b',
            createdAt: fixtures.now,
            updatedAt: fixtures.now,
            deletedAt: fixtures.now,
          ),
        ],
      );

      expect(resolver.resolvePartnerGroups(graph), isEmpty);
    });

    test('ignores missing and deleted endpoints', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('a'),
          fixtures.person('b', deletedAt: fixtures.now),
        ],
        partners: [
          fixtures.partner('a', 'b'),
          fixtures.partner('a', 'missing'),
        ],
      );

      expect(resolver.resolvePartnerGroups(graph), isEmpty);
    });

    test('ignores self partnerships', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a')],
        partners: [fixtures.partner('a', 'a')],
      );

      expect(resolver.resolvePartnerGroups(graph), isEmpty);
    });

    test('returns immutable partner groups', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('b')],
        partners: [fixtures.partner('a', 'b')],
      );

      final groups = resolver.resolvePartnerGroups(graph);

      expect(() => groups.clear(), throwsUnsupportedError);
      expect(() => groups.single.relationships.clear(), throwsUnsupportedError);
      expect(() => groups.single.personIds.clear(), throwsUnsupportedError);
    });
  });

  group('Parental grouping', () {
    test('returns no groups for an empty graph', () {
      expect(resolver.resolveParentalGroups(fixtures.graph()), isEmpty);
    });

    test('supports a single parent', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('x')],
        parents: [fixtures.parent('a', 'x')],
      );

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.parentIds, ['a']);
      expect(group.childIds, ['x']);
      expect(group.isSingleParent, isTrue);
      expect(group.isMultiParent, isFalse);
    });

    test('groups children with identical parents', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'x', 'y']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x'),
          fixtures.parent('a', 'y'),
          fixtures.parent('b', 'y'),
        ],
      );

      final groups = resolver.resolveParentalGroups(graph);

      expect(groups, hasLength(1));
      expect(groups.single.parentIds, ['a', 'b']);
      expect(groups.single.childIds, ['x', 'y']);
      expect(groups.single.relationships, hasLength(4));
    });

    test('separates half-siblings by parent set', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'x', 'y']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x'),
          fixtures.parent('a', 'y'),
          fixtures.parent('c', 'y'),
        ],
      );

      final groups = resolver.resolveParentalGroups(graph);

      expect(groups, hasLength(2));

      final first = groups.firstWhere((group) => group.containsChild('x'));

      final second = groups.firstWhere((group) => group.containsChild('y'));

      expect(first.parentIds, ['a', 'b']);
      expect(second.parentIds, ['a', 'c']);
      expect(first.containsParent('a'), isTrue);
      expect(second.containsParent('a'), isTrue);
    });

    test('supports parents without a partnership', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'x']) fixtures.person(id),
        ],
        parents: [fixtures.parent('a', 'x'), fixtures.parent('b', 'x')],
      );

      expect(resolver.resolvePartnerGroups(graph), isEmpty);

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.parentCount, 2);
    });

    test('does not infer parentage from marriage', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'x']) fixtures.person(id),
        ],
        partners: [fixtures.partner('a', 'b')],
        parents: [fixtures.parent('a', 'x')],
      );

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.parentIds, ['a']);
      expect(group.containsParent('b'), isFalse);
    });

    test('supports more than two parents', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'x']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x'),
          fixtures.parent('c', 'x', type: ParentRelationshipType.adoptive),
        ],
      );

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.parentCount, 3);
      expect(group.isMultiParent, isTrue);
    });

    test('preserves parental relationship types', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'x']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x', type: ParentRelationshipType.adoptive),
          fixtures.parent('c', 'x', type: ParentRelationshipType.step),
        ],
      );

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.relationships.map((r) => r.type).toSet(), {
        ParentRelationshipType.biological,
        ParentRelationshipType.adoptive,
        ParentRelationshipType.step,
      });
    });

    test('provides relationship lookup helpers', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'x', 'y']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x'),
          fixtures.parent('a', 'y'),
          fixtures.parent('b', 'y'),
        ],
      );

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.relationshipsForChild('x'), hasLength(2));
      expect(group.relationshipsForParent('a'), hasLength(2));
      expect(group.relationshipsForChild('missing'), isEmpty);
      expect(group.relationshipsForParent('missing'), isEmpty);
    });

    test('ignores invalid and deleted parent records', () {
      final graph = fixtures.graph(
        people: [
          fixtures.person('a'),
          fixtures.person('x'),
          fixtures.person('b', deletedAt: fixtures.now),
        ],
        parents: [
          fixtures.parent('a', 'x'),
          fixtures.parent('b', 'x'),
          fixtures.parent('missing', 'x'),
          fixtures.parent('x', 'x'),
          ParentRelationship(
            id: 'deleted',
            familyId: 'family-1',
            parentId: 'a',
            childId: 'x',
            createdAt: fixtures.now,
            updatedAt: fixtures.now,
            deletedAt: fixtures.now,
          ),
          ParentRelationship(
            id: 'foreign',
            familyId: 'family-2',
            parentId: 'a',
            childId: 'x',
            createdAt: fixtures.now,
            updatedAt: fixtures.now,
          ),
        ],
      );

      final group = resolver.resolveParentalGroups(graph).single;

      expect(group.parentIds, ['a']);
      expect(group.relationships, hasLength(1));
    });

    test('returns deterministic groups', () {
      final people = [
        for (final id in ['a', 'b', 'c', 'x', 'y']) fixtures.person(id),
      ];

      final parents = [
        fixtures.parent('a', 'x'),
        fixtures.parent('b', 'x'),
        fixtures.parent('a', 'y'),
        fixtures.parent('c', 'y'),
      ];

      final partners = [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')];

      final first = fixtures.graph(
        people: people,
        parents: parents,
        partners: partners,
      );

      final second = fixtures.graph(
        people: people.reversed.toList(),
        parents: parents.reversed.toList(),
        partners: partners.reversed.toList(),
      );

      expect(
        resolver
            .resolveParentalGroups(first)
            .map((group) => group.parentIds)
            .toList(),
        resolver
            .resolveParentalGroups(second)
            .map((group) => group.parentIds)
            .toList(),
      );

      expect(
        resolver
            .resolvePartnerGroups(first)
            .map((group) => group.personIds)
            .toList(),
        resolver
            .resolvePartnerGroups(second)
            .map((group) => group.personIds)
            .toList(),
      );
    });

    test('avoids delimiter collisions in group keys', () {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a,b', 'c', 'a', 'b,c', 'x', 'y'])
            fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a,b', 'x'),
          fixtures.parent('c', 'x'),
          fixtures.parent('a', 'y'),
          fixtures.parent('b,c', 'y'),
        ],
      );

      expect(resolver.resolveParentalGroups(graph), hasLength(2));
    });

    test('returns immutable parental groups', () {
      final graph = fixtures.graph(
        people: [fixtures.person('a'), fixtures.person('x')],
        parents: [fixtures.parent('a', 'x')],
      );

      final groups = resolver.resolveParentalGroups(graph);

      expect(() => groups.clear(), throwsUnsupportedError);
      expect(() => groups.single.parentIds.clear(), throwsUnsupportedError);
      expect(() => groups.single.childIds.clear(), throwsUnsupportedError);
      expect(() => groups.single.relationships.clear(), throwsUnsupportedError);
      expect(
        () => groups.single.relationshipsForChild('x').clear(),
        throwsUnsupportedError,
      );
    });
  });
}
