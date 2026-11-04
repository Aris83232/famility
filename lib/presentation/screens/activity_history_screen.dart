import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/history_entry.dart';
import '../../domain/enums/history_action.dart';
import '../../domain/enums/history_entity_type.dart';

class ActivityHistoryScreen extends ConsumerStatefulWidget {
  final String? familyId;
  final String? personId;
  final String? personName;

  const ActivityHistoryScreen({
    super.key,
    this.familyId,
    this.personId,
    this.personName,
  }) : assert(familyId != null || personId != null);

  @override
  ConsumerState<ActivityHistoryScreen> createState() =>
      _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends ConsumerState<ActivityHistoryScreen> {
  static const int _pageSize = 50;

  final List<HistoryEntry> _entries = [];

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;
  int _offset = 0;

  bool get _isPersonHistory => widget.personId != null;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<List<HistoryEntry>> _fetchEntries({required int offset}) {
    final service = ref.read(activityHistoryServiceProvider);

    if (_isPersonHistory) {
      return service.getForPerson(
        widget.personId!,
        limit: _pageSize,
        offset: offset,
      );
    }

    return service.getForFamily(
      widget.familyId!,
      limit: _pageSize,
      offset: offset,
    );
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _entries.clear();
      _offset = 0;
      _hasMore = true;
    });

    try {
      final result = await _fetchEntries(offset: 0);

      if (!mounted) return;

      setState(() {
        _entries.addAll(result);
        _offset = result.length;
        _hasMore = result.length == _pageSize;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await _fetchEntries(offset: _offset);

      if (!mounted) return;

      setState(() {
        _entries.addAll(result);
        _offset += result.length;
        _hasMore = result.length == _pageSize;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _clearHistory() async {
    if (_isPersonHistory) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Activity History?'),
        content: const Text(
          'This will permanently delete all activity history '
          'for this family. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear History'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref
          .read(activityHistoryServiceProvider)
          .clearForFamily(widget.familyId!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity history cleared.')),
      );

      await _loadInitial();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to clear history: $error')),
      );
    }
  }

  String _actionLabel(HistoryAction action) {
    switch (action) {
      case HistoryAction.created:
        return 'Created';
      case HistoryAction.updated:
        return 'Updated';
      case HistoryAction.deleted:
        return 'Deleted';
      case HistoryAction.restored:
        return 'Restored';
    }
  }

  IconData _actionIcon(HistoryAction action) {
    switch (action) {
      case HistoryAction.created:
        return Icons.add_circle_outline;
      case HistoryAction.updated:
        return Icons.edit_outlined;
      case HistoryAction.deleted:
        return Icons.delete_outline;
      case HistoryAction.restored:
        return Icons.restore;
    }
  }

  Color _actionColor(HistoryAction action, BuildContext context) {
    switch (action) {
      case HistoryAction.created:
        return Colors.green;
      case HistoryAction.updated:
        return Theme.of(context).colorScheme.primary;
      case HistoryAction.deleted:
        return Theme.of(context).colorScheme.error;
      case HistoryAction.restored:
        return Colors.teal;
    }
  }

  String _entityLabel(HistoryEntityType type) {
    switch (type) {
      case HistoryEntityType.family:
        return 'Family';
      case HistoryEntityType.person:
        return 'Person';
      case HistoryEntityType.nickname:
        return 'Nickname';
      case HistoryEntityType.parentRelationship:
        return 'Parent relationship';
      case HistoryEntityType.partnerRelationship:
        return 'Partner relationship';
      case HistoryEntityType.relationshipEvent:
        return 'Relationship event';
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/$year at $hour:$minute';
  }

  Widget _buildEntry(HistoryEntry entry) {
    final color = _actionColor(entry.action, context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(_actionIcon(entry.action), color: color),
        ),
        title: Text(
          entry.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(
              '${_actionLabel(entry.action)} · '
              '${_entityLabel(entry.entityType)}',
            ),
            if (entry.description?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 5),
              Text(entry.description!.trim()),
            ],
            const SizedBox(height: 5),
            Text(
              _formatDate(entry.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        isThreeLine: entry.description?.trim().isNotEmpty == true,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              const Text('Unable to load activity history.'),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadInitial,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_entries.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadInitial,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 140),
            Icon(Icons.history, size: 64),
            SizedBox(height: 16),
            Center(
              child: Text(
                'No activity recorded yet.',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInitial,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_entries.length} ${_entries.length == 1 ? 'entry' : 'entries'} loaded',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          for (final entry in _entries) _buildEntry(entry),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              'Unable to load more entries: $_error',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_hasMore)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: _isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton.icon(
                        onPressed: _loadMore,
                        icon: const Icon(Icons.expand_more),
                        label: const Text('Load More'),
                      ),
              ),
            ),
          if (!_hasMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('You have reached the end of the history.'),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isPersonHistory
        ? '${widget.personName ?? 'Person'} History'
        : 'Activity History';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadInitial,
            icon: const Icon(Icons.refresh),
          ),
          if (!_isPersonHistory)
            IconButton(
              tooltip: 'Clear History',
              onPressed: _entries.isEmpty ? null : _clearHistory,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }
}
