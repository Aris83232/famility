import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/partner_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/partner_relationship_type.dart';
import '../dialogs/add_partner_dialog.dart';
import '../dialogs/edit_partner_dialog.dart';

class PartnerRelationshipSection extends ConsumerStatefulWidget {
  final Person person;

  const PartnerRelationshipSection({
    super.key,
    required this.person,
  });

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
      final people = await ref.read(getPeopleProvider).execute(
            widget.person.familyId,
          );

      if (!mounted) {
        return;
      }

      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AddPartnerDialog(
            person: widget.person,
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
            content: Text('Partner added successfully.'),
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

  String _relationshipTypeLabel(
    PartnerRelationshipType type,
  ) {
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

  String _otherPersonId(
    PartnerRelationship relationship,
  ) {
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
          content: Text(
            'Partner relationship updated successfully.',
          ),
        ),
      );
    }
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
              const Text(
                'Unable to load partner relationships.',
              ),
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
              ...relationships.map(
                (relationship) {
                  final otherPersonId =
                      _otherPersonId(relationship);

                  return FutureBuilder<Person?>(
                    future: _getPerson(otherPersonId),
                    builder: (
                      context,
                      personSnapshot,
                    ) {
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

                      final partner = personSnapshot.data;

                      if (partner == null) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            child: Icon(
                              Icons.person_off_outlined,
                            ),
                          ),
                          title: const Text(
                            'Unknown partner',
                          ),
                          subtitle: Text(
                            _relationshipTypeLabel(
                              relationship.type,
                            ),
                          ),
                        );
                      }

                      return ListTile(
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
                          _relationshipTypeLabel(
                            relationship.type,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Edit relationship',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            _editRelationship(
                              relationship,
                              partner,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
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