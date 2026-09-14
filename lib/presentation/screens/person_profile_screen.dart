import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../../application/providers/service_providers.dart';
import '../../domain/entities/person.dart';

class PersonProfileScreen extends ConsumerWidget {
  final String personId;

  const PersonProfileScreen({super.key, required this.personId});

  Future<void> _editPerson(BuildContext context, Person person) async {
    await Navigator.of(context)
        .pushNamed(AppRouter.editPerson, arguments: person.id);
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Person')),
      body: FutureBuilder<Person?>(
        future: ref.read(getPersonProvider).execute(personId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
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
            return const Center(child: Text('Person not found.'));
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 48,
                  child: Text(
                    person.name.isNotEmpty ? person.name[0].toUpperCase() : '?',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  person.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _genderLabel(person),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 32),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('First name'),
                      subtitle: Text(
                        person.firstName?.isNotEmpty == true
                            ? person.firstName!
                            : 'Unknown',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Middle name'),
                      subtitle: Text(
                        person.middleName?.isNotEmpty == true
                            ? person.middleName!
                            : 'Unknown',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Last name'),
                      subtitle: Text(
                        person.lastName?.isNotEmpty == true
                            ? person.lastName!
                            : 'Unknown',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.wc),
                      title: const Text('Gender'),
                      subtitle: Text(_genderLabel(person)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (person.birthDate != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cake_outlined),
                    title: const Text('Birth date'),
                    subtitle: Text(person.birthDate.toString()),
                  ),
                ),
              if (person.deathDate != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_outlined),
                    title: const Text('Death date'),
                    subtitle: Text(person.deathDate.toString()),
                  ),
                ),
              if (person.birthPlace?.isNotEmpty == true)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Birth place'),
                    subtitle: Text(person.birthPlace!),
                  ),
                ),
              if (person.deathPlace?.isNotEmpty == true)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Death place'),
                    subtitle: Text(person.deathPlace!),
                  ),
                ),
              if (person.biography?.isNotEmpty == true)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Biography'),
                    subtitle: Text(person.biography!),
                  ),
                ),
              if (person.notes?.isNotEmpty == true)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.notes_outlined),
                    title: const Text('Notes'),
                    subtitle: Text(person.notes!),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _editPerson(context, person),
                icon: const Icon(Icons.edit),
                label: const Text('Edit Person'),
              ),
            ],
          );
        },
      ),
    );
  }
}
