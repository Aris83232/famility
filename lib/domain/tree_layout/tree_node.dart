import '../entities/person.dart';
import 'tree_point.dart';

class TreeNode {
  final Person person;
  final int generation;
  final TreePoint position;
  final double width;
  final double height;

  const TreeNode({
    required this.person,
    required this.generation,
    required this.position,
    required this.width,
    required this.height,
  });

  String get id => person.id;

  double get left => position.x;

  double get top => position.y;

  double get right => left + width;

  double get bottom => top + height;

  TreePoint get center {
    return TreePoint(left + width / 2, top + height / 2);
  }

  TreePoint get topCenter {
    return TreePoint(left + width / 2, top);
  }

  TreePoint get bottomCenter {
    return TreePoint(left + width / 2, bottom);
  }

  TreePoint get leftCenter {
    return TreePoint(left, top + height / 2);
  }

  TreePoint get rightCenter {
    return TreePoint(right, top + height / 2);
  }

  TreeNode copyWith({
    Person? person,
    int? generation,
    TreePoint? position,
    double? width,
    double? height,
  }) {
    return TreeNode(
      person: person ?? this.person,
      generation: generation ?? this.generation,
      position: position ?? this.position,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}
