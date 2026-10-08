import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/parent_relationship_type.dart';
import '../dialogs/add_child_dialog.dart';
import '../dialogs/edit_parent_dialog.dart';

class ChildRelationshipSection extends ConsumerStatefulWidget {
  final Person parent;

  const ChildRelationshipSection({
    super.key,
    required this.parent,
  });

  @override
  ConsumerState<ChildRelationshipSection> createState() =>
      _ChildRelationshipSectionState();
}

class _ChildRelationshipSectionState
    extends ConsumerState<ChildRelationshipSection> {
  late Future<List<ParentRelationship>> _relationshipsFuture;

  @override
  void initState() {
    super.initState();
    _loadRelationships();
  }

  void _loadRelationships() {
    _relationshipsFuture = ref
        .read(getParentRelationshipsProvider)
        .execute(widget.parent.id);
  }

  Future<void> _addChild() async {
    try {
      final people = await ref.read(getPeopleProvider).execute(
            widget.parent.familyId,
          );

      if (!mounted) return;

      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AddChildDialog(
            parent: widget.parent,
            people: people,
          );
        },
      );

      if (!mounted) return;

      if (result == true) {
        setState(_loadRelationships);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Child added successfully.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load people: $error'),
        ),
      );
    }
  }

  Future<Person?> _getPerson(String personId) {
    return ref.read(getPersonProvider).execute(personId);
  }

  String _relationshipTypeLabel(ParentRelationship relationship) {
    return switch (relationship.type) {
      ParentRelationshipType.biological => 'Biological',
      ParentRelationshipType.adoptive => 'Adoptive',
      ParentRelationshipType.step => 'Step',
      ParentRelationshipType.unknown => 'Unknown',
    };
  }

  Future<void> _editRelationship(
    ParentRelationship relationship,
    Person child,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return EditParentDialog(
          relationship: relationship,
          parent: widget.parent,
          child: child,
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      setState(_loadRelationships);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Child relationship updated successfully.'),
        ),
      );
    }
  }

  Future<void> _deleteRelationship(
    ParentRelationship relationship,
    Person child,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Parent Relationship'),
          content: Text(
            'Are you sure you want to remove ${widget.parent.name} as a parent of ${child.name}?\n\n'
            'The relationship will be removed from the active family tree but can be restored later.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    try {
      await ref
          .read(deleteParentRelationshipProvider)
          .execute(relationship.id);

      if (!mounted) return;

      setState(_loadRelationships);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parent relationship deleted.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to delete parent relationship: $error',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ParentRelationship>>(
      future: _relationshipsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Unable to load children.'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  setState(_loadRelationships);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          );
        }

        final relationships = snapshot.data ?? [];

        final children = relationships.where(
          (relationship) =>
              relationship.parentId == widget.parent.id,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (children.isEmpty)
              const Text('No children connected yet.')
            else
              ...children.map(
                (relationship) {
                  return FutureBuilder<Person?>(
                    future: _getPerson(relationship.childId),
                    builder: (context, personSnapshot) {
                      if (personSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text('Loading...'),
                        );
                      }

                      final child = personSnapshot.data;

                      if (child == null) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            child: Icon(Icons.person_off_outlined),
                          ),
                          title: const Text('Unknown child'),
                          subtitle: Text(
                            _relationshipTypeLabel(relationship),
                          ),
                        );
                      }

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          child: Text(
                            child.name.isNotEmpty
                                ? child.name[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(child.name),
                        subtitle: Text(
                          _relationshipTypeLabel(relationship),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit relationship',
                              onPressed: () {
                                _editRelationship(
                                  relationship,
                                  child,
                                );
                              },
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete relationship',
                              onPressed: () {
                                _deleteRelationship(
                                  relationship,
                                  child,
                                );
                              },
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _addChild,
              icon: const Icon(Icons.child_care_outlined),
              label: const Text('Add Child'),
            ),
          ],
        );
      },
    );
  }
}