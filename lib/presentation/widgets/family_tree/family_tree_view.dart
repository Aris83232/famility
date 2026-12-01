import 'package:flutter/material.dart';

import '../../../domain/tree_layout/tree_layout.dart';
import 'person_node.dart';
import 'relationship_painter.dart';

class FamilyTreeView extends StatelessWidget {
  final TreeLayout layout;

  final String? selectedPersonId;

  final ValueChanged<String>? onPersonTap;
  final VoidCallback? onBackgroundTap;

  final TransformationController? transformationController;

  final double minScale;
  final double maxScale;

  final bool panEnabled;
  final bool scaleEnabled;
  final bool dimUnrelatedEdges;

  const FamilyTreeView({
    super.key,
    required this.layout,
    this.selectedPersonId,
    this.onPersonTap,
    this.onBackgroundTap,
    this.transformationController,
    this.minScale = 0.1,
    this.maxScale = 3,
    this.panEnabled = true,
    this.scaleEnabled = true,
    this.dimUnrelatedEdges = true,
  }) : assert(minScale > 0),
       assert(maxScale >= minScale),
       assert(minScale <= 1),
       assert(maxScale >= 1);

  @override
  Widget build(BuildContext context) {
    if (layout.isEmpty) {
      return const _EmptyTreeView();
    }

    final colors = Theme.of(context).colorScheme;

    final activeSelection =
        selectedPersonId != null && layout.containsPerson(selectedPersonId!)
        ? selectedPersonId
        : null;

    return ColoredBox(
      color: colors.surface,
      child: InteractiveViewer(
        transformationController: transformationController,
        constrained: false,
        alignment: Alignment.topLeft,
        minScale: minScale,
        maxScale: maxScale,
        panEnabled: panEnabled,
        scaleEnabled: scaleEnabled,
        boundaryMargin: const EdgeInsets.all(double.infinity),
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          key: const ValueKey('family-tree-canvas'),
          width: layout.width,
          height: layout.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBackgroundTap,
                  child: const SizedBox.expand(),
                ),
              ),

              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: RelationshipPainter(
                        edges: layout.edges,
                        colors: colors,
                        selectedPersonId: activeSelection,
                        dimUnrelatedEdges: dimUnrelatedEdges,
                      ),
                    ),
                  ),
                ),
              ),

              for (final node in layout.nodes)
                Positioned(
                  key: ValueKey('tree-position-${node.id}'),
                  left: node.left,
                  top: node.top,
                  width: node.width,
                  height: node.height,
                  child: PersonNode(
                    key: ValueKey('tree-person-${node.id}'),
                    node: node,
                    isSelected: node.id == activeSelection,
                    isUnresolved: layout.isUnresolved(node.id),
                    onTap: onPersonTap == null
                        ? null
                        : () => onPersonTap!(node.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTreeView extends StatelessWidget {
  const _EmptyTreeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Your family tree is empty',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add people and relationships to '
              'start building your family tree.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
