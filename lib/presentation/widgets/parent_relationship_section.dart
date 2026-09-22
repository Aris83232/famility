import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/parent_relationship_type.dart';
import '../dialogs/add_parent_dialog.dart';

class ParentRelationshipSection extends ConsumerStatefulWidget {
  final Person child;

  const ParentRelationshipSection({
    super.key,
    required this.child,
  });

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
      final people = await ref.read(getPeopleProvider).execute(
            widget.child.familyId,
          );

      if (!mounted) {
        return;
      }

      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AddParentDialog(
            child: widget.child,
            people: people,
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
            content: Text('Parent added successfully.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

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
              ...relationships.map(
                (relationship) {
                  return FutureBuilder<Person?>(
                    future: _getPerson(relationship.parentId),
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

                      final parent = personSnapshot.data;

                      if (parent == null) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            child: Icon(Icons.person_off_outlined),
                          ),
                          title: const Text('Unknown parent'),
                          subtitle: Text(
                            _relationshipTypeLabel(relationship),
                          ),
                        );
                      }

                      return ListTile(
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
                          _relationshipTypeLabel(relationship),
                        ),
                      );
                    },
                  );
                },
              ),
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