import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../application/providers/person_nickname_providers.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/gender.dart';
import '../../domain/value_objects/family_date.dart';
import '../widgets/family_date_editor.dart';

class EditPersonScreen extends ConsumerStatefulWidget {
  final String personId;

  const EditPersonScreen({super.key, required this.personId});

  @override
  ConsumerState<EditPersonScreen> createState() => _EditPersonScreenState();
}

class _EditPersonScreenState extends ConsumerState<EditPersonScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _birthPlaceController = TextEditingController();
  final _deathPlaceController = TextEditingController();
  final _biographyController = TextEditingController();
  final _notesController = TextEditingController();

  Gender _gender = Gender.unknown;

  FamilyDate? _birthDate;
  FamilyDate? _deathDate;

  Person? _person;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPerson();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _nicknameController.dispose();
    _birthPlaceController.dispose();
    _deathPlaceController.dispose();
    _biographyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadPerson() async {
    try {
      final person = await ref.read(getPersonProvider).execute(widget.personId);

      if (!mounted) return;

      if (person == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final nicknames = await ref
          .read(personNicknameServiceProvider)
          .getForPerson(person.id);

      if (!mounted) return;

      _person = person;

      _firstNameController.text = person.firstName ?? '';
      _middleNameController.text = person.middleName ?? '';
      _lastNameController.text = person.lastName ?? '';

      _nicknameController.text = nicknames
          .map((nickname) => nickname.nickname)
          .join('\n');

      _birthPlaceController.text = person.birthPlace ?? '';
      _deathPlaceController.text = person.deathPlace ?? '';
      _biographyController.text = person.biography ?? '';
      _notesController.text = person.notes ?? '';

      _gender = person.gender;
      _birthDate = person.birthDate;
      _deathDate = person.deathDate;

      setState(() {
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to load person: $error')));
    }
  }

  String? _nullableText(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  List<String> _parseNicknames() {
    return _nicknameController.text
        .split('\n')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }

  String? _buildDisplayName() {
    final parts = [
      _firstNameController.text.trim(),
      _middleNameController.text.trim(),
      _lastNameController.text.trim(),
    ].where((value) => value.isNotEmpty).toList();

    if (parts.isEmpty) {
      return null;
    }

    return parts.join(' ');
  }

  Future<void> _save() async {
    final person = _person;

    if (person == null) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final now = DateTime.now();

    final updatedPerson = Person(
      id: person.id,
      familyId: person.familyId,
      firstName: _nullableText(_firstNameController),
      middleName: _nullableText(_middleNameController),
      lastName: _nullableText(_lastNameController),
      displayName: _buildDisplayName(),
      gender: _gender,
      birthDate: _birthDate,
      deathDate: _deathDate,
      birthPlace: _nullableText(_birthPlaceController),
      deathPlace: _nullableText(_deathPlaceController),
      biography: _nullableText(_biographyController),
      notes: _nullableText(_notesController),
      createdAt: person.createdAt,
      updatedAt: now,
      deletedAt: person.deletedAt,
    );

    try {
      final result = await ref
          .read(updatePersonProvider)
          .execute(updatedPerson);

      if (!mounted) return;

      if (!result.isValid) {
        final message = result.errors.map((error) => error.message).join('\n');

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));

        return;
      }

      await ref
          .read(personNicknameServiceProvider)
          .replaceForPerson(person.id, _parseNicknames());

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to save changes: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Person')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_person == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Person')),
        body: const Center(child: Text('Person not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Person')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Personal Information',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 24),

            TextFormField(
              controller: _firstNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _middleNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Middle Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _lastNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Last Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<Gender>(
              initialValue: _gender,
              decoration: const InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(),
              ),
              items: Gender.values.map((gender) {
                return DropdownMenuItem<Gender>(
                  value: gender,
                  child: Text(_genderLabel(gender)),
                );
              }).toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value == null) return;

                      setState(() {
                        _gender = value;
                      });
                    },
            ),

            const SizedBox(height: 32),

            Text('Nicknames', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 12),

            TextFormField(
              controller: _nicknameController,
              textCapitalization: TextCapitalization.words,
              maxLines: 3,
              minLines: 2,
              decoration: const InputDecoration(
                labelText: 'Nicknames',
                hintText: 'Enter one nickname per line',
                helperText: 'You can add, edit or remove multiple nicknames.',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 32),

            Text('Birth', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 12),

            FamilyDateEditor(
              label: 'Birth Date',
              initialValue: _birthDate,
              onChanged: (value) {
                setState(() {
                  _birthDate = value;
                });
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _birthPlaceController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Birth Place',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 32),

            Text('Death', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 12),

            FamilyDateEditor(
              label: 'Death Date',
              initialValue: _deathDate,
              onChanged: (value) {
                setState(() {
                  _deathDate = value;
                });
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _deathPlaceController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Death Place',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 32),

            Text(
              'Additional Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _biographyController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Biography',
                hintText: 'Write something about this person...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _notesController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Private notes about this person...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
