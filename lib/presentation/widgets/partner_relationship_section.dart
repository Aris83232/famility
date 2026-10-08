import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/partner_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/relationship_event.dart';
import '../../domain/enums/partner_relationship_type.dart';
import '../../domain/enums/relationship_event_type.dart';
import '../dialogs/add_partner_dialog.dart';
import '../dialogs/edit_partner_dialog.dart';
import '../dialogs/relationship_event_dialog.dart';

class PartnerRelationshipSection extends ConsumerStatefulWidget {
  final Person person;

  const PartnerRelationshipSection({super.key, required this.person});

  @override
  ConsumerState<PartnerRelationshipSection> createState() =>
      _PartnerRelationshipSectionState();
}

class _PartnerRelationshipSectionState
    extends ConsumerState<PartnerRelationshipSection> {
  late Future<List<PartnerRelationship>> _relationshipsFuture;

  @override
  void initState() {
    super.initState();
    _loadRelationships();
  }

  void _loadRelationships() {
    _relationshipsFuture = ref
        .read(getPartnerRelationshipsProvider)
        .execute(widget.person.id);
  }

  Future<void> _addPartner() async {
    try {
      final people = await ref
          .read(getPeopleProvider)
          .execute(widget.person.familyId);

      if (!mounted) {
        return;
      }

      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AddPartnerDialog(person: widget.person, people: people);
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
          const SnackBar(content: Text('Partner added successfully.')),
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

  String _relationshipTypeLabel(PartnerRelationshipType type) {
    return switch (type) {
      PartnerRelationshipType.marriage => 'Marriage',
      PartnerRelationshipType.partnership => 'Partnership',
      PartnerRelationshipType.engaged => 'Engaged',
      PartnerRelationshipType.separated => 'Separated',
      PartnerRelationshipType.divorced => 'Divorced',
      PartnerRelationshipType.widowed => 'Widowed',
      PartnerRelationshipType.ended => 'Ended',
      PartnerRelationshipType.unknown => 'Unknown',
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

    if (date == null) {
      return 'Date unknown';
    }

    if (date.qualifier.name == 'unknown') {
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

  String _otherPersonId(PartnerRelationship relationship) {
    if (relationship.personAId == widget.person.id) {
      return relationship.personBId;
    }

    return relationship.personAId;
  }

  Future<void> _editRelationship(
    PartnerRelationship relationship,
    Person partner,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return EditPartnerDialog(
          relationship: relationship,
          person: widget.person,
          partner: partner,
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
          content: Text('Partner relationship updated successfully.'),
        ),
      );
    }
  }

  Future<void> _deleteRelationship(
    PartnerRelationship relationship,
    Person partner,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Partner Relationship'),
          content: Text(
            'Are you sure you want to remove the partner relationship '
            'between ${widget.person.name} and ${partner.name}?\n\n'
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
      await ref
          .read(deletePartnerRelationshipProvider)
          .execute(relationship.id);

      if (!mounted) {
        return;
      }

      setState(() {
        _loadRelationships();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partner relationship deleted.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete partner relationship: $error'),
        ),
      );
    }
  }

  Future<void> _addEvent(PartnerRelationship relationship) async {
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

  Widget _buildEvents(PartnerRelationship relationship) {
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
    return FutureBuilder<List<PartnerRelationship>>(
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
              const Text('Unable to load partner relationships.'),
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
              const Text('No partners connected yet.')
            else
              ...relationships.map((relationship) {
                final otherPersonId = _otherPersonId(relationship);

                return FutureBuilder<Person?>(
                  future: _getPerson(otherPersonId),
                  builder: (context, personSnapshot) {
                    if (personSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Icon(Icons.person)),
                        title: Text('Loading...'),
                      );
                    }

                    final partner = personSnapshot.data;

                    if (partner == null) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_off_outlined),
                        ),
                        title: const Text('Unknown partner'),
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
                              partner.name.isNotEmpty
                                  ? partner.name[0].toUpperCase()
                                  : '?',
                            ),
                          ),
                          title: Text(partner.name),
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
                                  _editRelationship(relationship, partner);
                                },
                              ),
                              IconButton(
                                tooltip: 'Delete relationship',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  _deleteRelationship(relationship, partner);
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
              onPressed: _addPartner,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add Partner'),
            ),
          ],
        );
      },
    );
  }
}
