import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../../application/providers/family_graph_providers.dart';
import '../../application/providers/tree_layout_providers.dart';
import '../../domain/tree_layout/tree_layout.dart';
import '../widgets/family_tree/family_tree_view.dart';
import '../widgets/family_tree/relationship_legend.dart';

class FamilyTreeScreen extends ConsumerStatefulWidget {
  final String familyId;

  const FamilyTreeScreen({super.key, required this.familyId});

  @override
  ConsumerState<FamilyTreeScreen> createState() => _FamilyTreeScreenState();
}

class _FamilyTreeScreenState extends ConsumerState<FamilyTreeScreen> {
  final _transformationController = TransformationController();

  String? _selectedPersonId;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FamilyTreeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.familyId != widget.familyId) {
      _selectedPersonId = null;
      _transformationController.value = Matrix4.identity();
    }
  }

  void _refresh() {
    ref.invalidate(familyGraphProvider(widget.familyId));
  }

  void _selectPerson(String personId) {
    setState(() {
      _selectedPersonId = personId;
    });
  }

  void _clearSelection() {
    if (_selectedPersonId == null) return;

    setState(() {
      _selectedPersonId = null;
    });
  }

  void _resetViewport() {
    _transformationController.value = Matrix4.identity();
  }

  Future<void> _showRelationshipLegend() async {
    await RelationshipLegend.show(context);
  }

  Future<void> _openPerson(String personId) async {
    await Navigator.of(context)
        .pushNamed(AppRouter.personProfile, arguments: personId);

    if (!mounted) return;

    _refresh();
  }

  Future<void> _addPerson() async {
    await Navigator.of(context)
        .pushNamed(AppRouter.createPerson, arguments: widget.familyId);

    if (!mounted) return;

    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final layoutAsync = ref.watch(treeLayoutProvider(widget.familyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Tree'),
        actions: [
          IconButton(
            tooltip: 'Relationship legend',
            onPressed: _showRelationshipLegend,
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(
            tooltip: 'Reset viewport',
            onPressed: _resetViewport,
            icon: const Icon(Icons.center_focus_strong),
          ),
          IconButton(
            tooltip: 'Refresh family tree',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Add person',
            onPressed: _addPerson,
            icon: const Icon(Icons.person_add_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: layoutAsync.when(
          skipLoadingOnRefresh: false,
          skipLoadingOnReload: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _buildError(context),
          data: (layout) => _buildLayout(context, layout),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Unable to load family tree',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Please try refreshing the family data.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayout(BuildContext context, TreeLayout layout) {
    final selectedId = _selectedPersonId;

    final selectedNode = selectedId == null
        ? null
        : layout.nodeById(selectedId);

    return Column(
      children: [
        _TreeStatistics(layout: layout),

        if (layout.hasUnresolvedPeople)
          _AncestryWarning(count: layout.unresolvedPersonIds.length),

        const Divider(height: 1),

        Expanded(
          child: FamilyTreeView(
            layout: layout,
            selectedPersonId: selectedNode?.id,
            transformationController: _transformationController,
            onPersonTap: _selectPerson,
            onBackgroundTap: _clearSelection,
          ),
        ),

        if (layout.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: _addPerson,
              icon: const Icon(Icons.person_add),
              label: const Text('Add First Person'),
            ),
          ),

        if (selectedNode != null) ...[
          const Divider(height: 1),
          _SelectedPersonPanel(
            name: selectedNode.person.name,
            relationshipCount: layout.edgesForPerson(selectedNode.id).length,
            onOpenProfile: () => _openPerson(selectedNode.id),
            onClose: _clearSelection,
          ),
        ],
      ],
    );
  }
}

class _TreeStatistics extends StatelessWidget {
  final TreeLayout layout;

  const _TreeStatistics({required this.layout});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: _StatisticItem(label: 'People', value: layout.nodeCount),
            ),
            Expanded(
              child: _StatisticItem(
                label: 'Relationships',
                value: layout.edgeCount,
              ),
            ),
            Expanded(
              child: _StatisticItem(
                label: 'Generations',
                value: layout.generationCount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  final String label;
  final int value;

  const _StatisticItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium,
        ),
      ],
    );
  }
}

class _AncestryWarning extends StatelessWidget {
  final int count;

  const _AncestryWarning({required this.count});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: colors.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Unresolved ancestry for $count '
                '${count == 1 ? 'person' : 'people'}. '
                'Some relationships may be displayed '
                'in provisional positions.',
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedPersonPanel extends StatelessWidget {
  final String name;
  final int relationshipCount;
  final VoidCallback onOpenProfile;
  final VoidCallback onClose;

  const _SelectedPersonPanel({
    required this.name,
    required this.relationshipCount,
    required this.onOpenProfile,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: const Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '$relationshipCount '
                        '${relationshipCount == 1 ? 'relationship' : 'relationships'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Clear selection',
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: onOpenProfile,
              icon: const Icon(Icons.person_outline),
              label: const Text('View Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
