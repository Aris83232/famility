import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/partner_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/confidence.dart';
import '../../domain/enums/partner_relationship_type.dart';
import '../widgets/person_selector.dart';

class AddPartnerDialog extends ConsumerStatefulWidget {
  final Person person;
  final List<Person> people;

  const AddPartnerDialog({
    super.key,
    required this.person,
    required this.people,
  });

  @override
  ConsumerState<AddPartnerDialog> createState() =>
      _AddPartnerDialogState();
}

class _AddPartnerDialogState
    extends ConsumerState<AddPartnerDialog> {
  PartnerRelationshipType _type =
      PartnerRelationshipType.marriage;

  Confidence _confidence = Confidence.unknown;

  Person? _selectedPartner;
  bool _saving = false;

  String _typeLabel(PartnerRelationshipType type) {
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

  String _confidenceLabel(Confidence confidence) {
    return switch (confidence) {
      Confidence.confirmed => 'Confirmed',
      Confidence.probable => 'Probable',
      Confidence.possible => 'Possible',
      Confidence.unknown => 'Unknown',
    };
  }

  Future<void> _save() async {
    final partner = _selectedPartner;

    if (partner == null) {
      _showError('Please select a partner.');
      return;
    }

    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final now = DateTime.now();

    final relationship = PartnerRelationship(
      id: '${widget.person.id}_${partner.id}_${now.microsecondsSinceEpoch}',
      familyId: widget.person.familyId,
      personAId: widget.person.id,
      personBId: partner.id,
      type: _type,
      confidence: _confidence,
      createdAt: now,
      updatedAt: now,
    );

    try {
      final command =
          ref.read(createPartnerRelationshipProvider);

      final result = await command.execute(relationship);

      if (!mounted) {
        return;
      }

      if (!result.isValid) {
        setState(() {
          _saving = false;
        });

        _showValidationErrors(result.errors);
        return;
      }

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
      });

      _showError('Unable to add partner: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  void _showValidationErrors(List<dynamic> errors) {
    final message = errors
        .map((error) => error.message)
        .join('\n');

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cannot add partner'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Partner'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add a partner for ${widget.person.name}.',
                style:
                    Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              PersonSelector(
                people: widget.people,
                excludePersonId: widget.person.id,
                label: 'Partner',
                hint: 'Select partner',
                selectedPersonId:
                    _selectedPartner?.id,
                onChanged: (person) {
                  setState(() {
                    _selectedPartner = person;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<
                  PartnerRelationshipType>(
                initialValue: _type,
                decoration:
                    const InputDecoration(
                  labelText: 'Relationship type',
                  border: OutlineInputBorder(),
                ),
                items:
                    PartnerRelationshipType.values.map(
                  (type) {
                    return DropdownMenuItem<
                        PartnerRelationshipType>(
                      value: type,
                      child: Text(
                        _typeLabel(type),
                      ),
                    );
                  },
                ).toList(),
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _type = value;
                        });
                      },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Confidence>(
                initialValue: _confidence,
                decoration:
                    const InputDecoration(
                  labelText: 'Confidence',
                  border: OutlineInputBorder(),
                ),
                items: Confidence.values.map(
                  (confidence) {
                    return DropdownMenuItem<Confidence>(
                      value: confidence,
                      child: Text(
                        _confidenceLabel(
                          confidence,
                        ),
                      ),
                    );
                  },
                ).toList(),
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _confidence = value;
                        });
                      },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () {
                  Navigator.of(context).pop(false);
                },
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.favorite),
          label: Text(
            _saving ? 'Adding...' : 'Add Partner',
          ),
        ),
      ],
    );
  }
}