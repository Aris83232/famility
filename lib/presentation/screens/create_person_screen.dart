import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../application/providers/person_nickname_providers.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/gender.dart';
import '../../domain/value_objects/family_date.dart';
import '../widgets/family_date_editor.dart';

class CreatePersonScreen extends ConsumerStatefulWidget {
  final String familyId;

  const CreatePersonScreen({super.key, required this.familyId});

  @override
  ConsumerState<CreatePersonScreen> createState() => _CreatePersonScreenState();
}

class _CreatePersonScreenState extends ConsumerState<CreatePersonScreen> {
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

  bool _isSaving = false;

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
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final now = DateTime.now();

    final person = Person(
      id: now.microsecondsSinceEpoch.toString(),
      familyId: widget.familyId,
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
      createdAt: now,
      updatedAt: now,
    );

    try {
      final result = await ref.read(createPersonProvider).execute(person);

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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to create person: $error')),
      );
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
    return Scaffold(
      appBar: AppBar(title: const Text('Add Person')),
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
                helperText: 'You can add multiple nicknames.',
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
                    : const Icon(Icons.person_add),
                label: Text(_isSaving ? 'Saving...' : 'Create Person'),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
