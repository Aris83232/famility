import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../../application/providers/service_providers.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/date_precision.dart';
import '../../domain/enums/date_qualifier.dart';
import '../../domain/enums/gender.dart';
import '../widgets/child_relationship_section.dart';
import '../widgets/parent_relationship_section.dart';
import '../widgets/partner_relationship_section.dart';

class PersonProfileScreen extends ConsumerStatefulWidget {
  final String personId;

  const PersonProfileScreen({
    super.key,
    required this.personId,
  });

  @override
  ConsumerState<PersonProfileScreen> createState() =>
      _PersonProfileScreenState();
}

class _PersonProfileScreenState
    extends ConsumerState<PersonProfileScreen> {
  late Future<Person?> _personFuture;

  Person? _currentPerson;

  @override
  void initState() {
    super.initState();
    _loadPerson();
  }

  void _loadPerson() {
    _personFuture = ref.read(getPersonProvider).execute(
          widget.personId,
        );
  }

  Future<void> _editPerson() async {
    final result = await Navigator.of(context).pushNamed(
      AppRouter.editPerson,
      arguments: widget.personId,
    );

    if (!mounted) {
      return;
    }

    if (result == true) {
      setState(() {
        _loadPerson();
      });
    }
  }

  Future<void> _deletePerson(Person person) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Person?'),
          content: Text(
            'Are you sure you want to delete ${person.name}?\n\n'
            'The person will be removed from the active family view, '
            'but the record will remain recoverable.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(deletePersonProvider).execute(person.id);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Person deleted.'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete person: $error'),
        ),
      );
    }
  }

  String _genderLabel(Gender gender) {
    switch (gender) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.nonBinary:
        return 'Non-binary';
      case Gender.other:
        return 'Other';
      case Gender.unknown:
        return 'Unknown';
    }
  }

  String _formatFamilyDate(dynamic date) {
    if (date == null) {
      return 'Not recorded';
    }

    if (date.qualifier == DateQualifier.unknown) {
      return 'Unknown';
    }

    final year = date.year;
    final month = date.month;
    final day = date.day;

    String result;

    if (date.precision == DatePrecision.day &&
        year != null &&
        month != null &&
        day != null) {
      result = '${_monthName(month)} $day, $year';
    } else if (date.precision == DatePrecision.month &&
        year != null &&
        month != null) {
      result = '${_monthName(month)} $year';
    } else if (year != null) {
      result = '$year';
    } else if (month != null) {
      result = _monthName(month);
    } else if (day != null) {
      result = 'Day $day';
    } else {
      return 'Unknown';
    }

    switch (date.qualifier) {
      case DateQualifier.exact:
        return result;
      case DateQualifier.approximate:
        return 'About $result';
      case DateQualifier.before:
        return 'Before $result';
      case DateQualifier.after:
        return 'After $result';
      case DateQualifier.unknown:
        return 'Unknown';
    }

    return result;
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month < 1 || month > 12) {
      return 'Month $month';
    }

    return months[month - 1];
  }

  String _displayName(Person person) {
    final name = person.name;

    if (name.trim().isEmpty) {
      return 'Unknown person';
    }

    return name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Person',
            onPressed: _editPerson,
            icon: const Icon(Icons.edit),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              final person = _currentPerson;

              if (person == null) {
                return;
              }

              if (value == 'delete') {
                _deletePerson(person);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'delete',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline),
                  title: Text('Delete Person'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<Person?>(
        future: _personFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load person.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final person = snapshot.data;

          if (person == null) {
            return const Center(
              child: Text('Person not found.'),
            );
          }

          _currentPerson = person;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _loadPerson();
              });

              await _personFuture;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                _ProfileHeader(
                  name: _displayName(person),
                  gender: _genderLabel(person.gender),
                ),
                const SizedBox(height: 24),
                _SectionCard(
                  title: 'Birth',
                  icon: Icons.cake_outlined,
                  children: [
                    _InfoRow(
                      label: 'Date',
                      value: _formatFamilyDate(person.birthDate),
                    ),
                    _InfoRow(
                      label: 'Place',
                      value:
                          person.birthPlace?.trim().isNotEmpty == true
                              ? person.birthPlace!.trim()
                              : 'Not recorded',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Death',
                  icon: Icons.event_outlined,
                  children: [
                    _InfoRow(
                      label: 'Date',
                      value: _formatFamilyDate(person.deathDate),
                    ),
                    _InfoRow(
                      label: 'Place',
                      value:
                          person.deathPlace?.trim().isNotEmpty == true
                              ? person.deathPlace!.trim()
                              : 'Not recorded',
                    ),
                  ],
                ),
                if (person.biography?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Biography',
                    icon: Icons.menu_book_outlined,
                    children: [
                      Text(
                        person.biography!.trim(),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ],
                if (person.notes?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Notes',
                    icon: Icons.notes_outlined,
                    children: [
                      Text(
                        person.notes!.trim(),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Relationships',
                  icon: Icons.account_tree_outlined,
                  children: [
                    Text(
                      'Parents',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ParentRelationshipSection(
                      child: person,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Children',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ChildRelationshipSection(
                      parent: person,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Partners',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    PartnerRelationshipSection(
                      person: person,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: _editPerson,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Person'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _deletePerson(person),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete Person'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String gender;

  const _ProfileHeader({
    required this.name,
    required this.gender,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name == 'Unknown person'
        ? '?'
        : name.substring(0, 1).toUpperCase();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 42,
              child: Text(
                initial,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              gender,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}