import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/tree_layout/tree_edge.dart';
import '../../../domain/tree_layout/tree_layout.dart';
import '../../../domain/tree_layout/tree_node.dart';
import 'person_node.dart';
import 'relationship_painter.dart';
import 'tree_viewport_index.dart';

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

    if (layout.nodeCount >= 100 || layout.edgeCount >= 100) {
      return ColoredBox(
        color: colors.surface,
        child: _WindowedTree(view: this, colors: colors),
      );
    }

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
        child: _canvas(colors, layout.nodes, layout.edges),
      ),
    );
  }

  Widget _canvas(
    ColorScheme colors,
    List<TreeNode> nodes,
    List<TreeEdge> edges,
  ) {
    final activeSelection =
        selectedPersonId != null && layout.containsPerson(selectedPersonId!)
        ? selectedPersonId
        : null;

    return SizedBox(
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
                    edges: edges,
                    colors: colors,
                    selectedPersonId: activeSelection,
                    dimUnrelatedEdges: dimUnrelatedEdges,
                  ),
                ),
              ),
            ),
          ),

          for (final node in nodes)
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
                onTap: onPersonTap == null ? null : () => onPersonTap!(node.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _WindowedTree extends StatefulWidget {
  final FamilyTreeView view;
  final ColorScheme colors;

  const _WindowedTree({required this.view, required this.colors});

  @override
  State<_WindowedTree> createState() => _WindowedTreeState();
}

class _WindowedTreeState extends State<_WindowedTree> {
  static const double _buffer = 160;
  late TreeViewportIndex _index;
  static final _identity = Matrix4.identity();
  final _localController = TransformationController();
  TransformationController get _controller =>
      widget.view.transformationController ?? _localController;

  Rect? _coverage;
  Widget? _cachedCanvas;

  @override
  void initState() {
    super.initState();
    _index = TreeViewportIndex(widget.view.layout);
    _controller.addListener(_onTransform);
    _onTransform();
  }

  @override
  void dispose() {
    _controller.removeListener(_onTransform);
    _localController.dispose();
    super.dispose();
  }

  // A centered ancestor can be far outside the top-left corner. Only
  // reposition a blank home view. Leave explicit pans and zooms alone.
  void _onTransform() {
    if (_controller.value != _identity) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _controller.value != _identity) return;
      final size = context.size;
      if (size == null || size.isEmpty || !size.isFinite) return;

      final viewport = Offset.zero & size;
      final layout = widget.view.layout;
      for (final node in layout.nodes) {
        if (viewport.overlaps(
          Rect.fromLTWH(node.left, node.top, node.width, node.height),
        )) {
          return;
        }
      }

      final target = layout.nodes.first;
      _controller.value = Matrix4.translationValues(
        size.width / 2 - target.center.x,
        size.height / 2 - target.center.y,
        0,
      );
    });
  }

  @override
  void didUpdateWidget(covariant _WindowedTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous =
        oldWidget.view.transformationController ?? _localController;
    final changedController = !identical(previous, _controller);
    final changedLayout = !identical(widget.view.layout, oldWidget.view.layout);
    if (changedController) {
      previous.removeListener(_onTransform);
      _controller.addListener(_onTransform);
    }
    if (changedLayout) {
      _index = TreeViewportIndex(widget.view.layout);
    }
    if (changedLayout || changedController) _onTransform();
    // Parent rebuilds can change selection, callbacks, or theme.
    _cachedCanvas = null;
    _coverage = null;
  }

  Widget _visibleCanvas(Rect viewport) {
    final view = widget.view;
    if (!viewport.isFinite || viewport.isEmpty) {
      _coverage = null;
      _cachedCanvas = null;
      return view._canvas(widget.colors, view.layout.nodes, view.layout.edges);
    }

    // Reuse the same widget during small pans. Keep some room for card
    // shadows and line strokes. Shrink the retained set after zooming in.
    final cached = _cachedCanvas;
    final area = _coverage;
    final requiredArea = viewport.inflate(16);
    if (cached != null &&
        area != null &&
        requiredArea.left >= area.left &&
        requiredArea.right <= area.right &&
        requiredArea.top >= area.top &&
        requiredArea.bottom <= area.bottom &&
        area.width <= viewport.width + 4 * _buffer &&
        area.height <= viewport.height + 4 * _buffer) {
      return cached;
    }

    final nextArea = viewport.inflate(_buffer);
    final visible = _index.query(nextArea);
    final canvas = view._canvas(widget.colors, visible.nodes, visible.edges);
    _coverage = nextArea;
    _cachedCanvas = canvas;
    return canvas;
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    return InteractiveViewer.builder(
      transformationController: _controller,
      alignment: Alignment.topLeft,
      minScale: view.minScale,
      maxScale: view.maxScale,
      panEnabled: view.panEnabled,
      scaleEnabled: view.scaleEnabled,
      boundaryMargin: const EdgeInsets.all(double.infinity),
      clipBehavior: Clip.hardEdge,
      builder: (context, viewport) {
        final a = viewport.point0;
        final b = viewport.point1;
        final c = viewport.point2;
        final d = viewport.point3;
        return _visibleCanvas(
          Rect.fromLTRB(
            math.min(math.min(a.x, b.x), math.min(c.x, d.x)),
            math.min(math.min(a.y, b.y), math.min(c.y, d.y)),
            math.max(math.max(a.x, b.x), math.max(c.x, d.x)),
            math.max(math.max(a.y, b.y), math.max(c.y, d.y)),
          ),
        );
      },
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
