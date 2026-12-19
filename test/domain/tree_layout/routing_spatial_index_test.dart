import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:famility/domain/tree_layout/routing_spatial_index.dart';
import 'package:famility/domain/tree_layout/tree_point.dart';

void main() {
  group('RoutingSpatialIndex', () {
    test('finds cards touching an inclusive query boundary', () {
      final index = RoutingSpatialIndex<String>(cellSize: 10);

      index.add('left', const RoutingBounds(0, 0, 10, 10));
      index.add('right', const RoutingBounds(10, 0, 20, 10));
      index.add('far', const RoutingBounds(40, 40, 50, 50));

      expect(index.query(const RoutingBounds(10, 3, 10, 7)), ['left', 'right']);
    });

    test('does not duplicate entries stored in several cells', () {
      final index = RoutingSpatialIndex<String>(cellSize: 10);
      const bounds = RoutingBounds(0, 0, 30, 30);

      index.add('first', bounds);
      index.add('second', bounds);
      index.add('first', bounds);

      expect(index.query(bounds), ['first', 'second', 'first']);
      expect(index.length, 3);
    });

    test('handles negative coordinates and point queries', () {
      final index = RoutingSpatialIndex<int>(cellSize: 10);
      index.add(1, const RoutingBounds(-20, -20, -10, -10));
      index.add(2, const RoutingBounds(-10, -10, 0, 0));

      expect(index.query(const RoutingBounds(-10, -10, -10, -10)), [1, 2]);
      expect(index.query(const RoutingBounds(-9, -9, -9, -9)), [2]);
    });

    test('includes oversized segments without allocating excessive cells', () {
      final index = RoutingSpatialIndex<String>(
        cellSize: 10,
        maxCellsPerEntry: 4,
      );

      index.add('local', const RoutingBounds(0, 0, 5, 5));
      index.add('long', const RoutingBounds(0, 3, 1000000, 3));
      index.add('distant', const RoutingBounds(1000, 1000, 1010, 1010));

      expect(index.query(const RoutingBounds(2, 3, 2, 3)), ['local', 'long']);
      expect(index.query(const RoutingBounds(999999, 3, 999999, 3)), ['long']);
      expect(index.query(const RoutingBounds(-1, -1, 1000000, 1000000)), [
        'local',
        'long',
        'distant',
      ]);
    });

    test('matches brute-force intersection results for randomized bounds', () {
      final random = math.Random(83232);

      RoutingBounds randomBounds() {
        final x = random.nextInt(1000).toDouble() - 500;
        final y = random.nextInt(1000).toDouble() - 500;

        return RoutingBounds(
          x,
          y,
          x + random.nextInt(150),
          y + random.nextInt(150),
        );
      }

      final entries = List.generate(300, (_) => randomBounds());
      final index = RoutingSpatialIndex<int>(
        cellSize: 25,
        maxCellsPerEntry: 16,
      );

      for (var i = 0; i < entries.length; i++) {
        index.add(i, entries[i]);
      }

      for (var i = 0; i < 100; i++) {
        final query = randomBounds();
        final expected = [
          for (var j = 0; j < entries.length; j++)
            if (entries[j].intersects(query)) j,
        ];

        expect(index.query(query), expected);
      }
    });

    test('reference mode returns every entry in insertion order', () {
      final index = RoutingSpatialIndex<int>(enabled: false);

      index.add(1, const RoutingBounds(0, 0, 20, 20));
      index.add(2, const RoutingBounds(500, 500, 520, 520));

      expect(index.query(const RoutingBounds(0, 0, 1, 1)), [1, 2]);
    });

    test('normalizes segment direction and expands bounds', () {
      final bounds = RoutingBounds.segment(
        const TreePoint(40, 30),
        const TreePoint(10, 30),
      ).expanded(6);

      expect(bounds.left, 4);
      expect(bounds.right, 46);
      expect(bounds.top, 24);
      expect(bounds.bottom, 36);
    });
  });
}
