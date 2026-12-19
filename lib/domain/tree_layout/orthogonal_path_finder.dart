import 'dart:collection';
import 'dart:math' as math;

import 'node_positioning_result.dart';
import 'routing_spatial_index.dart';
import 'tree_node.dart';
import 'tree_point.dart';

/// Finds orthogonal routes inside the existing canvas without crossing cards.
class OrthogonalPathFinder {
  final bool useSpatialIndex;

  const OrthogonalPathFinder({this.useSpatialIndex = true});

  static const double _clearance = 6;
  static const double _bendCost = 12;
  static const double _crossingCost = 300;
  static const double _overlapCost = 3;

  OrthogonalRoutingSession createSession(
    NodePositioningResult positioning, {
    RoutingStatistics? statistics,
  }) {
    return OrthogonalRoutingSession._(
      positioning,
      statistics,
      useSpatialIndex: useSpatialIndex,
    );
  }

  // Standalone calls retain the original public API.
  List<TreePoint> find({
    required NodePositioningResult positioning,
    required TreeNode source,
    required TreeNode target,
    required List<TreePoint> preferredPath,
    List<List<TreePoint>> alternatives = const [],
    List<List<TreePoint>> previousRoutes = const [],
  }) {
    final session = createSession(positioning);
    for (final route in previousRoutes) {
      session.addRoute(route);
    }

    return findInSession(
      session: session,
      source: source,
      target: target,
      preferredPath: preferredPath,
      alternatives: alternatives,
    );
  }

  // The router shares one session across all edges in a layout.
  List<TreePoint> findInSession({
    required OrthogonalRoutingSession session,
    required TreeNode source,
    required TreeNode target,
    required List<TreePoint> preferredPath,
    List<List<TreePoint>> alternatives = const [],
  }) {
    if (preferredPath.length < 2) return const [];

    final start = preferredPath.first;
    final end = preferredPath.last;
    final routing = _RoutingGeometry(session, source, target);

    // The fast path covers ordinary links and nearby alternative lanes.
    List<TreePoint>? best;
    var bestCost = double.infinity;

    for (final candidate in [preferredPath, ...alternatives]) {
      if (candidate.isEmpty ||
          candidate.first != start ||
          candidate.last != end) {
        continue;
      }

      final points = _simplify(candidate);

      // Interaction penalties are nonnegative. A candidate whose basic
      // length and bend cost cannot win needs no geometry queries.
      if (routing.baseCost(points) >= bestCost - 0.000001) {
        session._statistics?._recordSkippedCandidate();
        continue;
      }

      session._statistics?._recordEvaluatedCandidate();
      if (!routing.isClear(points)) continue;

      final cost = routing.cost(points);
      if (cost < bestCost - 0.000001) {
        best = points;
        bestCost = cost;
      }
    }

    if (best != null) return List.unmodifiable(best);

    // Search a compressed visibility grid only when every simple route
    // is blocked. Prefer clearance around unrelated cards; allow exact
    // boundary contact if the configured spacing leaves no other route.
    final path =
        _search(routing, start, end, _clearance) ??
        _search(routing, start, end, 0);

    return List.unmodifiable(path ?? const <TreePoint>[]);
  }

  List<TreePoint>? _search(
    _RoutingGeometry routing,
    TreePoint start,
    TreePoint end,
    double clearance,
  ) {
    if (!routing.inBounds(start) || !routing.inBounds(end)) return null;
    if (start == end) {
      return routing.isClear([start, end]) ? [start, end] : null;
    }

    routing.session._statistics?._recordGridSearch();

    final (baseXs, baseYs) = routing.session._baseCoordinates;
    final xValues = <double>{...baseXs, start.x, end.x}.toList()..sort();
    final yValues = <double>{...baseYs, start.y, end.y}.toList()..sort();
    final columns = xValues.length;

    // Direction is part of the state so different approaches to the same
    // grid point can have different costs when the next segment bends.
    int stateId(int x, int y, int direction) =>
        (y * columns + x) * 3 + direction;

    TreePoint pointFor(int state) {
      final cell = state ~/ 3;
      return TreePoint(xValues[cell % columns], yValues[cell ~/ columns]);
    }

    final initial = stateId(
      xValues.indexOf(start.x),
      yValues.indexOf(start.y),
      0,
    );
    final endCell = yValues.indexOf(end.y) * columns + xValues.indexOf(end.x);

    final distances = <int, double>{initial: 0};
    final parents = <int, int>{};

    // Clearance is symmetric, while intersection penalties in the grid
    // are directional because arrival at an intersection is counted.
    final clearCache = <(int, int), bool>{};
    final interactionCache = <(int, int), double>{};

    var sequence = 0;

    final queue = SplayTreeSet<_SearchEntry>((a, b) {
      final comparison = a.priority.compareTo(b.priority);
      return comparison != 0 ? comparison : a.sequence.compareTo(b.sequence);
    });

    queue.add(_SearchEntry(initial, 0, _distance(start, end), sequence++));

    const directions = [(-1, 0, 1), (1, 0, 1), (0, -1, 2), (0, 1, 2)];

    while (queue.isNotEmpty) {
      final entry = queue.first;
      queue.remove(entry);

      if (distances[entry.state] != entry.cost) continue;

      routing.session._statistics?._recordExpandedState();

      final cell = entry.state ~/ 3;
      final incoming = entry.state % 3;

      if (cell == endCell) {
        final reversed = <TreePoint>[];
        var state = entry.state;

        while (true) {
          reversed.add(pointFor(state));
          final parent = parents[state];
          if (parent == null) break;
          state = parent;
        }

        final result = _simplify(reversed.reversed.toList());
        return routing.isClear(result) ? result : null;
      }

      final x = cell % columns;
      final y = cell ~/ columns;
      final from = pointFor(entry.state);

      for (final (dx, dy, direction) in directions) {
        final nextX = x + dx;
        final nextY = y + dy;

        if (nextX < 0 ||
            nextX >= columns ||
            nextY < 0 ||
            nextY >= yValues.length) {
          continue;
        }

        final to = TreePoint(xValues[nextX], yValues[nextY]);

        if (clearance > 0 &&
            ((entry.state == initial &&
                    !_leavesPort(routing.source, start, to)) ||
                (to == end && !_leavesPort(routing.target, end, from)))) {
          continue;
        }

        final nextCell = nextY * columns + nextX;
        final clearKey = cell < nextCell ? (cell, nextCell) : (nextCell, cell);

        final clear = clearCache.putIfAbsent(
          clearKey,
          () => routing.segmentIsClear(from, to, clearance: clearance),
        );

        if (!clear) continue;

        final nextState = stateId(nextX, nextY, direction);
        final turn = incoming != 0 && incoming != direction;

        final cost =
            entry.cost +
            _distance(from, to) +
            (turn ? _bendCost : 0.0) +
            interactionCache.putIfAbsent((
              cell,
              nextCell,
            ), () => routing.interactionCost(from, to, includeArrival: true));

        if (cost >= (distances[nextState] ?? double.infinity)) continue;

        distances[nextState] = cost;
        parents[nextState] = entry.state;
        queue.add(
          _SearchEntry(nextState, cost, cost + _distance(to, end), sequence++),
        );
      }
    }

    return null;
  }
}

/// Optional cumulative work counters, independent of hardware speed.
class RoutingStatistics {
  int _obstacleChecks = 0;
  int _segmentChecks = 0;
  int _evaluatedCandidates = 0;
  int _skippedCandidates = 0;
  int _gridSearches = 0;
  int _gridCoordinateBuilds = 0;
  int _expandedStates = 0;

  int get obstacleChecks => _obstacleChecks;
  int get segmentChecks => _segmentChecks;
  int get evaluatedCandidates => _evaluatedCandidates;
  int get skippedCandidates => _skippedCandidates;
  int get gridSearches => _gridSearches;
  int get gridCoordinateBuilds => _gridCoordinateBuilds;
  int get expandedStates => _expandedStates;

  void _recordObstacleCheck() {
    _obstacleChecks++;
  }

  void _recordSegmentCheck() {
    _segmentChecks++;
  }

  void _recordEvaluatedCandidate() {
    _evaluatedCandidates++;
  }

  void _recordSkippedCandidate() {
    _skippedCandidates++;
  }

  void _recordGridSearch() {
    _gridSearches++;
  }

  void _recordGridCoordinateBuild() {
    _gridCoordinateBuilds++;
  }

  void _recordExpandedState() {
    _expandedStates++;
  }
}

/// Owns all reusable geometry for one layout. No state survives a layout.
class OrthogonalRoutingSession {
  final NodePositioningResult positioning;
  final RoutingStatistics? _statistics;
  final RoutingSpatialIndex<TreeNode> _obstacles;
  final RoutingSpatialIndex<(TreePoint, TreePoint)> _segments;

  late final (Set<double>, Set<double>) _baseCoordinates =
      _buildBaseCoordinates();

  OrthogonalRoutingSession._(
    this.positioning,
    this._statistics, {
    required bool useSpatialIndex,
  }) : _obstacles = RoutingSpatialIndex<TreeNode>(enabled: useSpatialIndex),
       _segments = RoutingSpatialIndex<(TreePoint, TreePoint)>(
         enabled: useSpatialIndex,
       ) {
    for (final node in positioning.nodes) {
      _obstacles.add(
        node,
        RoutingBounds(node.left, node.top, node.right, node.bottom),
      );
    }
  }

  /// Add a completed edge exactly once, in routing order.
  void addRoute(List<TreePoint> points) {
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      if (a != b) _segments.add((a, b), RoutingBounds.segment(a, b));
    }
  }

  (Set<double>, Set<double>) _buildBaseCoordinates() {
    _statistics?._recordGridCoordinateBuild();

    final xs = <double>{0, positioning.width};
    final ys = <double>{0, positioning.height};
    const clearance = OrthogonalPathFinder._clearance;

    void addCoordinate(Set<double> axis, double value, double bound) {
      if (value >= 0 && value <= bound) axis.add(value);
    }

    for (final node in positioning.nodes) {
      for (final x in [node.left, node.right]) {
        addCoordinate(xs, x, positioning.width);
        addCoordinate(xs, x - clearance, positioning.width);
        addCoordinate(xs, x + clearance, positioning.width);
      }
      for (final y in [node.top, node.bottom]) {
        addCoordinate(ys, y, positioning.height);
        addCoordinate(ys, y - clearance, positioning.height);
        addCoordinate(ys, y + clearance, positioning.height);
      }
    }

    return (xs, ys);
  }
}

class _RoutingGeometry {
  final OrthogonalRoutingSession session;
  final TreeNode source;
  final TreeNode target;

  _RoutingGeometry(this.session, this.source, this.target);

  NodePositioningResult get positioning => session.positioning;

  bool inBounds(TreePoint point) =>
      point.x >= 0 &&
      point.x <= positioning.width &&
      point.y >= 0 &&
      point.y <= positioning.height;

  bool isClear(List<TreePoint> points) {
    if (points.length < 2 || !points.every(inBounds)) return false;

    for (var i = 1; i < points.length; i++) {
      if (!segmentIsClear(points[i - 1], points[i])) return false;
    }
    return true;
  }

  bool segmentIsClear(TreePoint a, TreePoint b, {double clearance = 0}) {
    if (!inBounds(a) || !inBounds(b)) return false;
    if (a.x != b.x && a.y != b.y) return false;

    final bounds = RoutingBounds.segment(
      a,
      b,
    ).expanded(clearance > 0 ? clearance + 0.000000001 : 0);

    for (final node in session._obstacles.query(bounds)) {
      session._statistics?._recordObstacleCheck();

      final margin = node.id == source.id || node.id == target.id
          ? 0.0
          : clearance;

      final left = node.left - margin;
      final right = node.right + margin;
      final top = node.top - margin;
      final bottom = node.bottom + margin;

      if (a.x == b.x) {
        if (a.x > left &&
            a.x < right &&
            math.max(a.y, b.y) > top &&
            math.min(a.y, b.y) < bottom) {
          return false;
        }
      } else {
        if (a.y > top &&
            a.y < bottom &&
            math.max(a.x, b.x) > left &&
            math.min(a.x, b.x) < right) {
          return false;
        }
      }
    }
    return true;
  }

  double baseCost(List<TreePoint> points) {
    var result = 0.0;

    for (var i = 1; i < points.length; i++) {
      result += _distance(points[i - 1], points[i]);

      if (i > 1 &&
          (points[i - 2].x == points[i - 1].x) !=
              (points[i - 1].x == points[i].x)) {
        result += OrthogonalPathFinder._bendCost;
      }
    }

    return result;
  }

  double cost(List<TreePoint> points) {
    var result = 0.0;

    for (var i = 1; i < points.length; i++) {
      result += _distance(points[i - 1], points[i]);
      result += interactionCost(points[i - 1], points[i]);

      if (i > 1 &&
          (points[i - 2].x == points[i - 1].x) !=
              (points[i - 1].x == points[i].x)) {
        result += OrthogonalPathFinder._bendCost;
      }
    }

    return result;
  }

  double interactionCost(
    TreePoint a,
    TreePoint b, {
    bool includeArrival = false,
  }) {
    if (a == b) return 0;

    var result = 0.0;
    final horizontal = a.y == b.y;

    final bounds = RoutingBounds.segment(a, b);

    for (final (c, d) in session._segments.query(bounds)) {
      session._statistics?._recordSegmentCheck();

      final otherHorizontal = c.y == d.y;

      if (horizontal == otherHorizontal) {
        if (horizontal && a.y == c.y) {
          result +=
              _overlap(a.x, b.x, c.x, d.x) * OrthogonalPathFinder._overlapCost;
        } else if (!horizontal && a.x == c.x) {
          result +=
              _overlap(a.y, b.y, c.y, d.y) * OrthogonalPathFinder._overlapCost;
        }
        continue;
      }

      // Count perpendicular intersections away from the ends of the
      // existing segment. Grid steps also count arrival at an intersection
      // so a crossing cannot evade the cost by landing on a grid vertex.
      final crosses = horizontal
          ? _between(c.x, a.x, b.x, includeArrival) &&
                _between(a.y, c.y, d.y, false)
          : _between(c.y, a.y, b.y, includeArrival) &&
                _between(a.x, c.x, d.x, false);

      if (crosses) result += OrthogonalPathFinder._crossingCost;
    }

    return result;
  }
}

class _SearchEntry {
  final int state;
  final double cost;
  final double priority;
  final int sequence;

  const _SearchEntry(this.state, this.cost, this.priority, this.sequence);
}

bool _leavesPort(TreeNode node, TreePoint anchor, TreePoint next) {
  if (anchor == node.rightCenter) return next.x > anchor.x;
  if (anchor == node.leftCenter) return next.x < anchor.x;
  if (anchor == node.topCenter) return next.y < anchor.y;
  if (anchor == node.bottomCenter) return next.y > anchor.y;
  return true;
}

double _distance(TreePoint a, TreePoint b) =>
    (a.x - b.x).abs() + (a.y - b.y).abs();

double _overlap(double a, double b, double c, double d) => math.max(
  0.0,
  math.min(math.max(a, b), math.max(c, d)) -
      math.max(math.min(a, b), math.min(c, d)),
);

bool _between(double value, double a, double b, bool includeArrival) =>
    (value > math.min(a, b) && value < math.max(a, b)) ||
    (includeArrival && value == b && a != b);

List<TreePoint> _simplify(List<TreePoint> points) {
  final result = <TreePoint>[];

  for (final point in points) {
    if (result.isNotEmpty && result.last == point) continue;

    while (result.length >= 2) {
      final a = result[result.length - 2];
      final b = result.last;
      final collinear =
          (a.x == b.x && b.x == point.x) || (a.y == b.y && b.y == point.y);

      if (!collinear ||
          _distance(a, b) + _distance(b, point) != _distance(a, point)) {
        break;
      }
      result.removeLast();
    }

    result.add(point);
  }

  // Two cards can touch when a spacing option is zero.
  if (result.length == 1 && points.length >= 2) result.add(result.single);

  return result;
}
