import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/entities/person.dart';
import 'package:famility/domain/entities/parent_relationship.dart';
import 'package:famility/domain/entities/partner_relationship.dart';
import 'package:famility/domain/enums/parent_relationship_type.dart';
import 'package:famility/domain/enums/partner_relationship_type.dart';
import 'package:famility/domain/tree_layout/generation_resolver.dart';

final now = DateTime.utc(2026, 1, 1);

Person person(String id, {DateTime? deletedAt}) {
  return Person(
    id: id,
    familyId: 'family-1',
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
  );
}

ParentRelationship parent(
  String parentId,
  String childId, {
  ParentRelationshipType type = ParentRelationshipType.biological,
  DateTime? deletedAt,
}) {
  return ParentRelationship(
    id: '$parentId-$childId',
    familyId: 'family-1',
    parentId: parentId,
    childId: childId,
    type: type,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
  );
}

PartnerRelationship partner(
  String firstId,
  String secondId, {
  PartnerRelationshipType type = PartnerRelationshipType.marriage,
}) {
  return PartnerRelationship(
    id: '$firstId-$secondId',
    familyId: 'family-1',
    personAId: firstId,
    personBId: secondId,
    type: type,
    createdAt: now,
    updatedAt: now,
  );
}

FamilyGraph graph({
  List<Person> people = const [],
  List<ParentRelationship> parents = const [],
  List<PartnerRelationship> partners = const [],
}) {
  return FamilyGraph(
    familyId: 'family-1',
    people: people,
    parentRelationships: parents,
    partnerRelationships: partners,
  );
}

void main() {
  const resolver = GenerationResolver();

  group('GenerationResolver', () {
    test('resolves an empty family', () {
      final result = resolver.resolve(graph());

      expect(result.isEmpty, isTrue);
      expect(result.personCount, 0);
      expect(result.generationCount, 0);
    });

    test('assigns generation zero to an isolated person', () {
      final result = resolver.resolve(graph(people: [person('p1')]));

      expect(result.generationOf('p1'), 0);
    });

    test('assigns generations to parent and child', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2')],
          parents: [parent('p1', 'p2')],
        ),
      );

      expect(result.generationOf('p1'), 0);
      expect(result.generationOf('p2'), 1);
    });

    test('resolves four generations', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3'), person('p4')],
          parents: [parent('p1', 'p2'), parent('p2', 'p3'), parent('p3', 'p4')],
        ),
      );

      expect(result.generations, {'p1': 0, 'p2': 1, 'p3': 2, 'p4': 3});

      expect(result.generationCount, 4);
      expect(result.maxGeneration, 3);
    });

    test('places siblings in the same generation', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [parent('p1', 'p2'), parent('p1', 'p3')],
        ),
      );

      expect(result.peopleInGeneration(1), ['p2', 'p3']);
    });

    test('supports multiple parents', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [parent('p1', 'p3'), parent('p2', 'p3')],
        ),
      );

      expect(result.generationOf('p1'), 0);
      expect(result.generationOf('p2'), 0);
      expect(result.generationOf('p3'), 1);
    });

    test('uses the deepest parent generation', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3'), person('p4')],
          parents: [parent('p1', 'p2'), parent('p2', 'p4'), parent('p3', 'p4')],
        ),
      );

      expect(result.generationOf('p4'), 2);
    });

    test('aligns an unconstrained partner', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [parent('p1', 'p2')],
          partners: [partner('p2', 'p3')],
        ),
      );

      expect(result.generationOf('p2'), 1);
      expect(result.generationOf('p3'), 1);
    });

    test('supports multiple partners', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3'), person('p4')],
          parents: [parent('p1', 'p2')],
          partners: [
            partner('p2', 'p3'),
            partner('p2', 'p4', type: PartnerRelationshipType.divorced),
          ],
        ),
      );

      expect(result.generationOf('p2'), 1);
      expect(result.generationOf('p3'), 1);
      expect(result.generationOf('p4'), 1);
    });

    test('prioritizes ancestry over partner alignment', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [parent('p1', 'p2'), parent('p2', 'p3')],
          partners: [partner('p1', 'p3')],
        ),
      );

      expect(result.generationOf('p1'), 0);
      expect(result.generationOf('p2'), 1);
      expect(result.generationOf('p3'), 2);
    });

    test('supports disconnected family branches', () {
      final result = resolver.resolve(
        graph(
          people: [
            person('p1'),
            person('p2'),
            person('p3'),
            person('p4'),
            person('p5'),
          ],
          parents: [parent('p1', 'p2'), parent('p3', 'p4')],
        ),
      );

      expect(result.generations, {'p1': 0, 'p2': 1, 'p3': 0, 'p4': 1, 'p5': 0});
    });

    test('supports adoptive and step relationships', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [
            parent('p1', 'p3', type: ParentRelationshipType.adoptive),
            parent('p2', 'p3', type: ParentRelationshipType.step),
          ],
        ),
      );

      expect(result.generationOf('p3'), 1);
    });

    test('ignores deleted people', () {
      final result = resolver.resolve(
        graph(
          people: [
            person('p1'),
            person('p2', deletedAt: now),
          ],
          parents: [parent('p1', 'p2')],
        ),
      );

      expect(result.personCount, 1);
      expect(result.generationOf('p2'), isNull);
    });

    test('ignores deleted relationships', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2')],
          parents: [parent('p1', 'p2', deletedAt: now)],
        ),
      );

      expect(result.generationOf('p1'), 0);
      expect(result.generationOf('p2'), 0);
    });

    test('ignores relationships with missing endpoints', () {
      final result = resolver.resolve(
        graph(people: [person('p1')], parents: [parent('missing', 'p1')]),
      );

      expect(result.generationOf('p1'), 0);
      expect(result.hasUnresolvedPeople, isFalse);
    });

    test('detects circular ancestry without hanging', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [parent('p1', 'p2'), parent('p2', 'p3'), parent('p3', 'p1')],
        ),
      );

      expect(result.hasUnresolvedPeople, isTrue);

      expect(result.unresolvedPersonIds, unorderedEquals(['p1', 'p2', 'p3']));

      expect(result.personCount, 3);
    });

    test('preserves valid disconnected nodes during a cycle', () {
      final result = resolver.resolve(
        graph(
          people: [person('p1'), person('p2'), person('p3')],
          parents: [parent('p1', 'p2'), parent('p2', 'p1')],
        ),
      );

      expect(result.generationOf('p3'), 0);

      expect(result.unresolvedPersonIds, unorderedEquals(['p1', 'p2']));
    });

    test('produces deterministic results', () {
      final people = [person('p1'), person('p2'), person('p3')];

      final parents = [parent('p1', 'p2'), parent('p2', 'p3')];

      final first = resolver.resolve(graph(people: people, parents: parents));

      final second = resolver.resolve(
        graph(
          people: people.reversed.toList(),
          parents: parents.reversed.toList(),
        ),
      );

      expect(first.generations, second.generations);
    });

    test('returns immutable generation data', () {
      final result = resolver.resolve(graph(people: [person('p1')]));

      expect(() => result.generations['p1'] = 10, throwsUnsupportedError);

      expect(
        () => result.unresolvedPersonIds.add('p1'),
        throwsUnsupportedError,
      );
    });
  });
}
