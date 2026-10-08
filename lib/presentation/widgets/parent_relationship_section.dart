import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/relationship_event.dart';
import '../../domain/enums/parent_relationship_type.dart';
import '../../domain/enums/relationship_event_type.dart';
import '../dialogs/add_parent_dialog.dart';
import '../dialogs/edit_parent_dialog.dart';
import '../dialogs/relationship_event_dialog.dart';

class ParentRelationshipSection extends ConsumerStatefulWidget {
  final Person child;

  const ParentRelationshipSection({super.key, required this.child});

  @override
  ConsumerState<ParentRelationshipSection> createState() =>
      _ParentRelationshipSectionState();
}

class _ParentRelationshipSectionState
    extends ConsumerState<ParentRelationshipSection> {
  late Future<List<ParentRelationship>> _relationshipsFuture;

  @override
  void initState() {
    super.initState();
    _loadRelationships();
  }

  void _loadRelationships() {
    _relationshipsFuture = ref
        .read(getParentRelationshipsProvider)
        .execute(widget.child.id);
  }

  Future<void> _addParent() async {
    try {
      final people = await ref
          .read(getPeopleProvider)
          .execute(widget.child.familyId);

      if (!mounted) {
        return;
      }

      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AddParentDialog(child: widget.child, people: people);
        },
      );

      if (!mounted) {
        return;
      }

      if (result == true) {
        setState(() {
          _loadRelationships();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parent added successfully.')),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to load people: $error')));
    }
  }

  Future<Person?> _getPerson(String personId) {
    return ref.read(getPersonProvider).execute(personId);
  }

  Future<List<RelationshipEvent>> _getEvents(String relationshipId) {
    return ref.read(getRelationshipEventsProvider).execute(relationshipId);
  }

  String _relationshipTypeLabel(ParentRelationshipType type) {
    return switch (type) {
      ParentRelationshipType.biological => 'Biological',
      ParentRelationshipType.adoptive => 'Adoptive',
      ParentRelationshipType.step => 'Step',
      ParentRelationshipType.unknown => 'Unknown',
    };
  }

  String _eventTypeLabel(RelationshipEventType type) {
    return switch (type) {
      RelationshipEventType.engaged => 'Engaged',
      RelationshipEventType.married => 'Married',
      RelationshipEventType.separated => 'Separated',
      RelationshipEventType.reconciled => 'Reconciled',
      RelationshipEventType.divorced => 'Divorced',
      RelationshipEventType.annulled => 'Annulled',
      RelationshipEventType.widowed => 'Widowed',
      RelationshipEventType.ended => 'Ended',
    };
  }

  String _formatEventDate(RelationshipEvent event) {
    final date = event.date;

    if (date == null || date.qualifier.name == 'unknown') {
      return 'Date unknown';
    }

    String value;

    if (date.year != null && date.month != null && date.day != null) {
      value =
          '${date.year}-${date.month!.toString().padLeft(2, '0')}-'
          '${date.day!.toString().padLeft(2, '0')}';
    } else if (date.year != null && date.month != null) {
      value = '${date.year}-${date.month!.toString().padLeft(2, '0')}';
    } else if (date.year != null) {
      value = '${date.year}';
    } else {
      return 'Date unknown';
    }

    return switch (date.qualifier.name) {
      'approximate' => 'About $value',
      'before' => 'Before $value',
      'after' => 'After $value',
      _ => value,
    };
  }

  Future<void> _editRelationship(
    ParentRelationship relationship,
    Person parent,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return EditParentDialog(
          relationship: relationship,
          parent: parent,
          child: widget.child,
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (result == true) {
      setState(() {
        _loadRelationships();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parent relationship updated successfully.'),
        ),
      );
    }
  }

  Future<void> _deleteRelationship(
    ParentRelationship relationship,
    Person parent,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Parent Relationship'),
          content: Text(
            'Are you sure you want to remove the parent relationship '
            'between ${parent.name} and ${widget.child.name}?\n\n'
            'The relationship will be removed from the active family '
            'tree but can be restored later.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    try {
      await ref.read(deleteParentRelationshipProvider).execute(relationship.id);

      if (!mounted) {
        return;
      }

      setState(() {
        _loadRelationships();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Parent relationship deleted.'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              _restoreRelationship(relationship.id);
            },
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete parent relationship: $error')),
      );
    }
  }

  Future<void> _restoreRelationship(String relationshipId) async {
    try {
      await ref.read(restoreParentRelationshipProvider).execute(relationshipId);

      if (!mounted) {
        return;
      }

      setState(() {
        _loadRelationships();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Parent relationship restored.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to restore parent relationship: $error'),
        ),
      );
    }
  }

  Future<void> _addEvent(ParentRelationship relationship) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return RelationshipEventDialog(relationshipId: relationship.id);
      },
    );

    if (!mounted) {
      return;
    }

    if (result == true) {
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Relationship event added.')),
      );
    }
  }

  Future<void> _editEvent(RelationshipEvent event) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return RelationshipEventDialog(
          relationshipId: event.relationshipId,
          event: event,
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (result == true) {
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Relationship event updated.')),
      );
    }
  }

  Future<void> _deleteEvent(RelationshipEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Relationship Event'),
          content: Text(
            'Are you sure you want to permanently delete the '
            '${_eventTypeLabel(event.type).toLowerCase()} event?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    try {
      await ref.read(deleteRelationshipEventProvider).execute(event.id);

      if (!mounted) {
        return;
      }

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Relationship event deleted.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete relationship event: $error')),
      );
    }
  }

  Widget _buildEvents(ParentRelationship relationship) {
    return FutureBuilder<List<RelationshipEvent>>(
      future: _getEvents(relationship.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Unable to load relationship events.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          );
        }

        final events = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Events', style: Theme.of(context).textTheme.titleSmall),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    _addEvent(relationship);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Event'),
                ),
              ],
            ),
            if (events.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('No relationship events recorded.'),
              )
            else
              ...events.map((event) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(_eventTypeLabel(event.type)),
                  subtitle: Text(_formatEventDate(event)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit event',
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () {
                          _editEvent(event);
                        },
                      ),
                      IconButton(
                        tooltip: 'Delete event',
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () {
                          _deleteEvent(event);
                        },
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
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
              const Text('Unable to load parent relationships.'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _loadRelationships();
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          );
        }

        final relationships = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (relationships.isEmpty)
              const Text('No parents connected yet.')
            else
              ...relationships.map((relationship) {
                return FutureBuilder<Person?>(
                  future: _getPerson(relationship.parentId),
                  builder: (context, personSnapshot) {
                    if (personSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Icon(Icons.person)),
                        title: Text('Loading...'),
                      );
                    }

                    final parent = personSnapshot.data;

                    if (parent == null) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_off_outlined),
                        ),
                        title: const Text('Unknown parent'),
                        subtitle: Text(
                          _relationshipTypeLabel(relationship.type),
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            child: Text(
                              parent.name.isNotEmpty
                                  ? parent.name[0].toUpperCase()
                                  : '?',
                            ),
                          ),
                          title: Text(parent.name),
                          subtitle: Text(
                            _relationshipTypeLabel(relationship.type),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit relationship',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () {
                                  _editRelationship(relationship, parent);
                                },
                              ),
                              IconButton(
                                tooltip: 'Delete relationship',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  _deleteRelationship(relationship, parent);
                                },
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 56),
                          child: _buildEvents(relationship),
                        ),
                        const Divider(),
                      ],
                    );
                  },
                );
              }),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _addParent,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add Parent'),
            ),
          ],
        );
      },
    );
  }
}
