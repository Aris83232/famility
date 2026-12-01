import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/enums/parent_relationship_type.dart';
import '../../../domain/enums/partner_relationship_type.dart';
import 'relationship_style.dart';

class RelationshipLegend extends StatelessWidget {
  const RelationshipLegend({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const RelationshipLegend(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      title: const Text('Relationship Legend'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Understand the connections displayed '
                'in your family tree.',
              ),
              const SizedBox(height: 20),
              Text('Parental relationships', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final type in ParentRelationshipType.values)
                _LegendEntry(
                  label: _parentLabel(type),
                  style: RelationshipStyle.forParent(type, colors),
                ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Text('Partner relationships', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              _LegendEntry(
                label: 'Marriage / Partnership',
                style: RelationshipStyle.forPartner(
                  PartnerRelationshipType.marriage,
                  colors,
                ),
              ),
              _LegendEntry(
                label: 'Engaged',
                style: RelationshipStyle.forPartner(
                  PartnerRelationshipType.engaged,
                  colors,
                ),
              ),
              _LegendEntry(
                label: 'Separated / Divorced / Widowed / Ended',
                style: RelationshipStyle.forPartner(
                  PartnerRelationshipType.ended,
                  colors,
                ),
              ),
              _LegendEntry(
                label: 'Unknown partner type',
                style: RelationshipStyle.forPartner(
                  PartnerRelationshipType.unknown,
                  colors,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Connections represent recorded relationships. '
                'A person may have multiple parental relationships.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Selecting a person highlights their connections. '
                'Some relationship types share the same line style. '
                'Open a person profile for exact relationship details.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  static String _parentLabel(ParentRelationshipType type) {
    return switch (type) {
      ParentRelationshipType.biological => 'Biological parent',
      ParentRelationshipType.adoptive => 'Adoptive parent',
      ParentRelationshipType.step => 'Stepparent',
      ParentRelationshipType.unknown => 'Unknown parent type',
    };
  }
}

class _LegendEntry extends StatelessWidget {
  final String label;
  final RelationshipStyle style;

  const _LegendEntry({required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              key: ValueKey('legend-sample-$label'),
              size: const Size(56, 20),
              painter: RelationshipLegendLinePainter(style),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class RelationshipLegendLinePainter extends CustomPainter {
  final RelationshipStyle style;

  const RelationshipLegendLinePainter(this.style);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()
      ..color = style.color
      ..strokeWidth = style.strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final inset = style.strokeWidth / 2;
    final start = inset;
    final end = size.width - inset;
    final y = size.height / 2;

    if (end <= start) return;

    final interval = style.dashLength + style.gapLength;

    if (!style.isDashed || !interval.isFinite || interval <= 0) {
      canvas.drawLine(Offset(start, y), Offset(end, y), paint);
      return;
    }

    var x = start;

    while (x < end) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + style.dashLength, end), y),
        paint,
      );

      x += interval;
    }
  }

  @override
  bool shouldRepaint(covariant RelationshipLegendLinePainter oldDelegate) {
    return style.color != oldDelegate.style.color ||
        style.strokeWidth != oldDelegate.style.strokeWidth ||
        style.dashLength != oldDelegate.style.dashLength ||
        style.gapLength != oldDelegate.style.gapLength;
  }
}
