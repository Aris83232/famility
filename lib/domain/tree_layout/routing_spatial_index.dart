import 'dart:math' as math;

import 'tree_point.dart';

/// Closed axis-aligned bounds used only for broad-phase filtering.
class RoutingBounds {
  final double left;
  final double top;
  final double right;
  final double bottom;

  const RoutingBounds(this.left, this.top, this.right, this.bottom);

  factory RoutingBounds.segment(TreePoint a, TreePoint b) {
    return RoutingBounds(
      math.min(a.x, b.x),
      math.min(a.y, b.y),
      math.max(a.x, b.x),
      math.max(a.y, b.y),
    );
  }

  RoutingBounds expanded(double margin) => RoutingBounds(
    left - margin,
    top - margin,
    right + margin,
    bottom + margin,
  );

  bool intersects(RoutingBounds other) =>
      left <= other.right &&
      right >= other.left &&
      top <= other.bottom &&
      bottom >= other.top;
}

typedef _CellSpan = ({int left, int top, int right, int bottom});

/// Append-only spatial hash with a conservative fallback for very large
/// bounds. The returned candidates preserve insertion order, including
/// duplicate values inserted as distinct entries.
class RoutingSpatialIndex<T> {
  final double cellSize;
  final int maxCellsPerEntry;
  final bool enabled;

  final _entries = <(T, RoutingBounds)>[];
  final _cells = <(int, int), List<int>>{};
  final _overflow = <int>[];

  RoutingSpatialIndex({
    this.cellSize = 128,
    this.maxCellsPerEntry = 128,
    this.enabled = true,
  }) : assert(cellSize > 0 && cellSize < double.infinity),
       assert(maxCellsPerEntry > 0);

  int get length => _entries.length;

  void add(T value, RoutingBounds bounds) {
    final index = _entries.length;
    _entries.add((value, bounds));

    if (!enabled) return;

    final span = _span(bounds);

    if (span == null) {
      _overflow.add(index);
      return;
    }

    for (var x = span.left; x <= span.right; x++) {
      for (var y = span.top; y <= span.bottom; y++) {
        _cells.putIfAbsent((x, y), () => <int>[]).add(index);
      }
    }
  }

  Iterable<T> query(RoutingBounds bounds) sync* {
    // Reference mode deliberately returns all entries for exact-geometry
    // checks, just like the original router did.
    if (!enabled) {
      for (final (value, _) in _entries) {
        yield value;
      }
      return;
    }

    final span = _span(bounds);

    if (span == null) {
      for (final (value, entryBounds) in _entries) {
        if (entryBounds.intersects(bounds)) yield value;
      }
      return;
    }

    final candidates = <int>{..._overflow};

    for (var x = span.left; x <= span.right; x++) {
      for (var y = span.top; y <= span.bottom; y++) {
        final cell = _cells[(x, y)];
        if (cell != null) candidates.addAll(cell);
      }
    }

    final ordered = candidates.toList()..sort();

    for (final index in ordered) {
      final (value, entryBounds) = _entries[index];
      if (entryBounds.intersects(bounds)) yield value;
    }
  }

  _CellSpan? _span(RoutingBounds bounds) {
    final scaled = [
      bounds.left / cellSize,
      bounds.top / cellSize,
      bounds.right / cellSize,
      bounds.bottom / cellSize,
    ];

    // Avoid enormous loops or integer conversion overflow for custom
    // canvas sizes. Oversized bounds still participate in all queries.
    if (scaled.any((value) => !value.isFinite || value.abs() > 1e12)) {
      return null;
    }

    final left = scaled[0].floor();
    final top = scaled[1].floor();
    final right = scaled[2].floor();
    final bottom = scaled[3].floor();

    final columns = right - left + 1;
    final rows = bottom - top + 1;

    if (columns <= 0 ||
        rows <= 0 ||
        columns > maxCellsPerEntry ||
        rows > maxCellsPerEntry ||
        columns > maxCellsPerEntry ~/ rows) {
      return null;
    }

    return (left: left, top: top, right: right, bottom: bottom);
  }
}
