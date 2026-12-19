import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famility/application/providers/family_graph_providers.dart';
import 'package:famility/application/providers/tree_layout_providers.dart';
import 'package:famility/application/services/tree_layout_executor.dart';
import 'package:famility/domain/entities/family_graph.dart';
import 'package:famility/domain/tree_layout/tree_layout.dart';
import 'package:famility/domain/tree_layout/tree_layout_engine.dart';
import 'package:famility/domain/tree_layout/tree_layout_options.dart';

import '../../domain/tree_layout/generation_resolver_test.dart' as fixtures;

const _engine = TreeLayoutEngine();
const _options = TreeLayoutOptions();
const _executor = TreeLayoutExecutor();
const _forceWorker = TreeLayoutExecutor(personThreshold: 1);

FamilyGraph _tree(int count) => fixtures.graph(
  people: [for (var i = 0; i < count; i++) fixtures.person('p$i')],
  parents: [
    for (var i = 1; i < count; i++) fixtures.parent('p${(i - 1) ~/ 2}', 'p$i'),
  ],
);

// A fresh isolate gets its own initial value. This checks where the engine
// actually ran without depending on the isolate name or execution time.
bool _onCaller = false;

class _ProbeEngine extends TreeLayoutEngine {
  const _ProbeEngine();

  @override
  TreeLayout layout(
    FamilyGraph graph, {
    TreeLayoutOptions options = const TreeLayoutOptions(),
  }) {
    return TreeLayout.empty(_onCaller ? 'caller' : 'worker');
  }
}

class _FailingEngine extends TreeLayoutEngine {
  const _FailingEngine();

  @override
  TreeLayout layout(
    FamilyGraph graph, {
    TreeLayoutOptions options = const TreeLayoutOptions(),
  }) {
    throw StateError('Layout failure for ${graph.familyId}');
  }
}

void _compare(TreeLayout actual, TreeLayout expected) {
  expect(actual.familyId, expected.familyId);
  expect(actual.width, expected.width);
  expect(actual.height, expected.height);
  expect(actual.generations, expected.generations);
  expect(actual.unresolvedPersonIds, expected.unresolvedPersonIds);
  expect(actual.nodeCount, expected.nodeCount);
  expect(actual.edgeCount, expected.edgeCount);
  for (var i = 0; i < actual.nodeCount; i++) {
    final a = actual.nodes[i];
    final b = expected.nodes[i];
    expect(a.id, b.id);
    expect(a.generation, b.generation);
    expect(a.position, b.position);
    expect(a.width, b.width);
    expect(a.height, b.height);
  }
  for (var i = 0; i < actual.edgeCount; i++) {
    final a = actual.edges[i];
    final b = expected.edges[i];
    expect(a.id, b.id);
    expect(a.type, b.type);
    expect(a.sourcePersonId, b.sourcePersonId);
    expect(a.targetPersonId, b.targetPersonId);
    expect(a.points, b.points, reason: a.id);
  }
}

void main() {
  group('Background tree layout', () {
    test('empty families keep their identity', () async {
      final graph = _tree(0);
      final result = await _executor.layout(
        graph,
        engine: _engine,
        options: _options,
      );
      expect(result.familyId, graph.familyId);
      expect(result.isEmpty, isTrue);
      expect(_executor.usesWorker(graph), isFalse);
    });

    test('person threshold is inclusive', () {
      expect(_executor.usesWorker(_tree(99)), isFalse);
      expect(_executor.usesWorker(_tree(100)), !kIsWeb);
    });

    test('relationship threshold counts both kinds of link', () {
      const executor = TreeLayoutExecutor(relationshipThreshold: 3);
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c']) fixtures.person(id),
        ],
        parents: [fixtures.parent('a', 'c'), fixtures.parent('b', 'c')],
        partners: [fixtures.partner('a', 'b')],
      );
      expect(executor.usesWorker(_tree(3)), isFalse);
      expect(executor.usesWorker(graph), !kIsWeb);
    });

    test('small layouts execute on the caller', () async {
      _onCaller = true;
      addTearDown(() {
        _onCaller = false;
      });
      final layout = await _executor.layout(
        _tree(2),
        engine: const _ProbeEngine(),
        options: _options,
      );
      expect(layout.familyId, 'caller');
    });

    test('large native layouts run on a separate isolate', () async {
      _onCaller = true;
      addTearDown(() {
        _onCaller = false;
      });
      final layout = await _executor.layout(
        _tree(100),
        engine: const _ProbeEngine(),
        options: _options,
      );
      expect(layout.familyId, kIsWeb ? 'caller' : 'worker');
    });

    test('preserves custom sizing and parent and partner routes', () async {
      final graph = fixtures.graph(
        people: [
          for (final id in ['a', 'b', 'c', 'd', 'e']) fixtures.person(id),
        ],
        parents: [
          fixtures.parent('a', 'd'),
          fixtures.parent('b', 'd'),
          fixtures.parent('a', 'e'),
          fixtures.parent('c', 'e'),
        ],
        partners: [fixtures.partner('a', 'b'), fixtures.partner('a', 'c')],
      );
      const options = TreeLayoutOptions(
        nodeWidth: 216,
        nodeHeight: 110,
        verticalSpacing: 140,
        padding: 32,
      );
      final expected = _engine.layout(graph, options: options);
      final layout = await _forceWorker.layout(
        graph,
        engine: _engine,
        options: options,
      );
      _compare(layout, expected);
      expect(layout.edgesForPerson('a'), hasLength(4));
      expect(layout.nodeById('a')!.width, 216);
      expect(() => layout.edges.clear(), throwsUnsupportedError);
    });

    test('retains unresolved cycle information', () async {
      final graph = fixtures.graph(
        people: [
          fixtures.person('a'),
          fixtures.person('b'),
          fixtures.person('c'),
        ],
        parents: [
          fixtures.parent('a', 'b'),
          fixtures.parent('b', 'c'),
          fixtures.parent('c', 'a'),
        ],
      );
      final result = await _forceWorker.layout(
        graph,
        engine: _engine,
        options: _options,
      );
      _compare(result, _engine.layout(graph));
      expect(result.unresolvedPersonIds, containsAll(['a', 'b', 'c']));
    });

    test('reports worker errors to the caller', () async {
      await expectLater(
        _forceWorker.layout(
          _tree(4),
          engine: const _FailingEngine(),
          options: _options,
        ),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('Layout failure for family-1'),
          ),
        ),
      );
    });

    test('Riverpod uses the configured executor and engine', () async {
      _onCaller = true;
      addTearDown(() {
        _onCaller = false;
      });
      final graph = _tree(4);
      final container = ProviderContainer(
        overrides: [
          familyGraphProvider(graph.familyId)
              .overrideWith((ref) async => graph),
          treeLayoutEngineProvider.overrideWithValue(const _ProbeEngine()),
          treeLayoutExecutorProvider.overrideWithValue(_forceWorker),
        ],
      );
      addTearDown(container.dispose);
      final provider = treeLayoutProvider(graph.familyId);
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      final layout = await container.read(provider.future);
      expect(layout.familyId, kIsWeb ? 'caller' : 'worker');
    });

    test('500-person result matches the synchronous engine', () async {
      final graph = _tree(500);
      var ticks = 0;
      final timer = Timer.periodic(const Duration(milliseconds: 5), (_) {
        ticks++;
      });
      final watch = Stopwatch()..start();
      final TreeLayout result;
      try {
        result = await _executor.layout(
          graph,
          engine: _engine,
          options: _options,
        );
      } finally {
        watch.stop();
        timer.cancel();
      }

      expect(result.nodeCount, 500);
      expect(result.edgeCount, 499);
      _compare(result, _engine.layout(graph));
      debugPrint(
        '500-person layout: ${watch.elapsedMilliseconds} ms including '
        'dispatch, $ticks caller timer ticks, '
        'worker enabled: ${_executor.usesWorker(graph)}',
      );
    });
  });
}
