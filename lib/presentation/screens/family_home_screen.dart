import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../../application/providers/service_providers.dart';
import '../../domain/entities/family.dart';
import '../../domain/entities/person.dart';

class FamilyHomeScreen extends ConsumerStatefulWidget {
  final String familyId;

  const FamilyHomeScreen({super.key, required this.familyId});

  @override
  ConsumerState<FamilyHomeScreen> createState() => _FamilyHomeScreenState();
}

class _FamilyHomeScreenState extends ConsumerState<FamilyHomeScreen> {
  Future<(Family?, List<Person>)> _loadFamilyData() async {
    final family = await ref.read(getFamilyProvider).execute(widget.familyId);

    final people = await ref.read(getPeopleProvider).execute(widget.familyId);

    return (family, people);
  }

  Future<void> _openFamilyTree() async {
    await Navigator.of(context)
        .pushNamed(AppRouter.familyTree, arguments: widget.familyId);

    if (!mounted) return;

    setState(() {});
  }

  Future<void> _addPerson() async {
    await Navigator.of(context)
        .pushNamed(AppRouter.createPerson, arguments: widget.familyId);

    if (!mounted) return;

    setState(() {});
  }

  Future<void> _openPerson(Person person) async {
    await Navigator.of(context)
        .pushNamed(AppRouter.personProfile, arguments: person.id);

    if (!mounted) return;

    setState(() {});
  }

  Future<void> _openPersonHistory(Person person) async {
    await Navigator.of(context).pushNamed(
      AppRouter.personActivityHistory,
      arguments: PersonHistoryArguments(
        personId: person.id,
        personName: person.name,
      ),
    );
  }

  Future<void> _openFamilyHistory() async {
    await Navigator.of(context)
        .pushNamed(AppRouter.activityHistory, arguments: widget.familyId);
  }

  String _genderLabel(Person person) {
    switch (person.gender.name) {
      case 'male':
        return 'Male';
      case 'female':
        return 'Female';
      case 'nonBinary':
        return 'Non-binary';
      case 'other':
        return 'Other';
      case 'unknown':
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Family'),
        actions: [
          IconButton(
            tooltip: 'Activity History',
            onPressed: _openFamilyHistory,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: FutureBuilder<(Family?, List<Person>)>(
        future: _loadFamilyData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load family.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const Center(child: Text('Unable to load family data.'));
          }

          final family = data.$1;
          final people = data.$2;

          if (family == null) {
            return const Center(child: Text('Family not found.'));
          }

          final familyName =
              family.name != null && family.name!.trim().isNotEmpty
              ? family.name!.trim()
              : 'Unnamed Family';

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                familyName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '${people.length} '
                '${people.length == 1 ? 'person' : 'people'}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _openFamilyTree,
                icon: const Icon(Icons.account_tree_outlined),
                label: const Text('View Family Tree'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _addPerson,
                icon: const Icon(Icons.person_add),
                label: const Text('Add Person'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _openFamilyHistory,
                icon: const Icon(Icons.history),
                label: const Text('View Activity History'),
              ),
              const SizedBox(height: 32),
              Text('People', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (people.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.people_outline, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'No people added yet.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Add the first person to start building '
                          'your family.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final person in people)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          person.name.isNotEmpty
                              ? person.name[0].toUpperCase()
                              : '?',
                        ),
                      ),
                      title: Text(person.name),
                      subtitle: Text(_genderLabel(person)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Person Activity History',
                            onPressed: () => _openPersonHistory(person),
                            icon: const Icon(Icons.history),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () => _openPerson(person),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
