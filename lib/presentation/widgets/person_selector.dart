import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/person_nickname_providers.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/person_nickname.dart';

class PersonSelector extends ConsumerStatefulWidget {
  final List<Person> people;
  final String? selectedPersonId;
  final String? excludePersonId;
  final String label;
  final String hint;
  final ValueChanged<Person?> onChanged;

  const PersonSelector({
    super.key,
    required this.people,
    required this.onChanged,
    this.selectedPersonId,
    this.excludePersonId,
    this.label = 'Person',
    this.hint = 'Select a person',
  });

  @override
  ConsumerState<PersonSelector> createState() => _PersonSelectorState();
}

class _PersonSelectorState extends ConsumerState<PersonSelector> {
  String _searchQuery = '';

  List<Person> get _availablePeople {
    return widget.people.where((person) {
      if (person.isDeleted) {
        return false;
      }

      if (widget.excludePersonId != null &&
          person.id == widget.excludePersonId) {
        return false;
      }

      return true;
    }).toList();
  }

  List<Person> _filteredPeople(
    Map<String, List<PersonNickname>> nicknamesByPerson,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _availablePeople;
    }

    return _availablePeople.where((person) {
      if (person.name.toLowerCase().contains(query)) {
        return true;
      }

      final nicknames = nicknamesByPerson[person.id] ?? [];

      return nicknames.any(
        (nickname) => nickname.nickname.toLowerCase().contains(query),
      );
    }).toList();
  }

  Person? get _selectedPerson {
    final selectedId = widget.selectedPersonId;

    if (selectedId == null) {
      return null;
    }

    for (final person in _availablePeople) {
      if (person.id == selectedId) {
        return person;
      }
    }

    return null;
  }

  Future<void> _openSelector() async {
    final availablePeople = _availablePeople;

    final nicknames = await ref
        .read(personNicknameServiceProvider)
        .getForPeople(availablePeople.map((person) => person.id));

    if (!mounted) {
      return;
    }

    final nicknamesByPerson = <String, List<PersonNickname>>{};

    for (final nickname in nicknames) {
      nicknamesByPerson.putIfAbsent(nickname.personId, () => []).add(nickname);
    }

    _searchQuery = '';

    final selected = await showModalBottomSheet<Person?>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final people = _filteredPeople(nicknamesByPerson);

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.75,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    children: [
                      Text(
                        widget.label,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: 'Search',
                          hintText: 'Search by name or nickname',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    setModalState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                ),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setModalState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: people.isEmpty
                            ? const Center(
                                child: Text('No matching people found.'),
                              )
                            : ListView.separated(
                                itemCount: people.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final person = people[index];
                                  final isSelected =
                                      person.id == widget.selectedPersonId;

                                  final personNicknames =
                                      nicknamesByPerson[person.id] ?? [];

                                  final subtitleParts = <String>[];

                                  if (person.isUnknownPerson) {
                                    subtitleParts.add('Unknown person');
                                  }

                                  if (personNicknames.isNotEmpty) {
                                    subtitleParts.add(
                                      'Also known as: ${personNicknames.map((item) => item.nickname).join(', ')}',
                                    );
                                  }

                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text(
                                        person.name.isNotEmpty
                                            ? person.name[0].toUpperCase()
                                            : '?',
                                      ),
                                    ),
                                    title: Text(person.name),
                                    subtitle: subtitleParts.isEmpty
                                        ? null
                                        : Text(subtitleParts.join(' • ')),
                                    trailing: isSelected
                                        ? const Icon(Icons.check)
                                        : null,
                                    onTap: () {
                                      Navigator.of(context).pop(person);
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (selected != null) {
      widget.onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedPerson = _selectedPerson;

    return InkWell(
      onTap: _openSelector,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: widget.label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: selectedPerson == null
            ? Text(
                widget.hint,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            : Text(selectedPerson.name),
      ),
    );
  }
}
