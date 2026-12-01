import 'package:flutter/material.dart';

import '../../../domain/enums/parent_relationship_type.dart';
import '../../../domain/enums/partner_relationship_type.dart';
import '../../../domain/tree_layout/tree_edge.dart';

class RelationshipStyle {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  const RelationshipStyle({
    required this.color,
    this.strokeWidth = 2,
    this.dashLength = 0,
    this.gapLength = 0,
  }) : assert(strokeWidth > 0),
       assert(dashLength >= 0),
       assert(gapLength >= 0);

  bool get isDashed => dashLength > 0 && gapLength > 0;

  RelationshipStyle copyWith({
    Color? color,
    double? strokeWidth,
    double? dashLength,
    double? gapLength,
  }) {
    return RelationshipStyle(
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      dashLength: dashLength ?? this.dashLength,
      gapLength: gapLength ?? this.gapLength,
    );
  }

  static RelationshipStyle forEdge(TreeEdge edge, ColorScheme colors) {
    if (edge.isParentChild) {
      return forParent(edge.parentRelationship!.type, colors);
    }

    return forPartner(edge.partnerRelationship!.type, colors);
  }

  static RelationshipStyle forParent(
    ParentRelationshipType type,
    ColorScheme colors,
  ) {
    final isDark = colors.brightness == Brightness.dark;

    switch (type) {
      case ParentRelationshipType.biological:
        return RelationshipStyle(color: colors.onSurfaceVariant);

      case ParentRelationshipType.adoptive:
        return RelationshipStyle(
          color: isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E),
          dashLength: 7,
          gapLength: 4,
        );

      case ParentRelationshipType.step:
        return RelationshipStyle(
          color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
          dashLength: 3,
          gapLength: 4,
        );

      case ParentRelationshipType.unknown:
        return RelationshipStyle(
          color: colors.outline,
          dashLength: 2,
          gapLength: 5,
        );
    }
  }

  static RelationshipStyle forPartner(
    PartnerRelationshipType type,
    ColorScheme colors,
  ) {
    final color = colors.brightness == Brightness.dark
        ? const Color(0xFFC084FC)
        : const Color(0xFF9333EA);

    switch (type) {
      case PartnerRelationshipType.marriage:
      case PartnerRelationshipType.partnership:
        return RelationshipStyle(color: color, strokeWidth: 2.5);

      case PartnerRelationshipType.engaged:
        return RelationshipStyle(color: color, dashLength: 8, gapLength: 4);

      case PartnerRelationshipType.separated:
      case PartnerRelationshipType.divorced:
      case PartnerRelationshipType.widowed:
      case PartnerRelationshipType.ended:
        return RelationshipStyle(color: color, dashLength: 3, gapLength: 5);

      case PartnerRelationshipType.unknown:
        return RelationshipStyle(
          color: colors.outline,
          dashLength: 2,
          gapLength: 5,
        );
    }
  }
}
