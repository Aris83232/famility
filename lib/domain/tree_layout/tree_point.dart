class TreePoint {
  final double x;
  final double y;

  const TreePoint(this.x, this.y);

  static const zero = TreePoint(0, 0);

  TreePoint translate(double dx, double dy) {
    return TreePoint(x + dx, y + dy);
  }

  @override
  bool operator ==(Object other) {
    return other is TreePoint && other.x == x && other.y == y;
  }

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'TreePoint($x, $y)';
}
