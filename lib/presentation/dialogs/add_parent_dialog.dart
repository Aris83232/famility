import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/confidence.dart';
import '../../domain/enums/parent_relationship_type.dart';
import '../../domain/enums/parent_role.dart';
import '../widgets/person_selector.dart';

class AddParentDialog extends ConsumerStatefulWidget {
  final Person child;
  final List<Person> people;

  const AddParentDialog({
    super.key,
    required this.child,
    required this.people,
  });

  @override
  ConsumerState<AddParentDialog> createState() => _AddParentDialogState();
}

class _AddParentDialogState extends ConsumerState<AddParentDialog> {
  ParentRelationshipType _type = ParentRelationshipType.biological;
  ParentRole _role = ParentRole.unspecified;
  Confidence _confidence = Confidence.unknown;

  Person? _selectedParent;
  bool _saving = false;

  String _typeLabel(ParentRelationshipType type) {
    return switch (type) {
      ParentRelationshipType.biological => 'Biological',
      ParentRelationshipType.adoptive => 'Adoptive',
      ParentRelationshipType.step => 'Step',
      ParentRelationshipType.unknown => 'Unknown',
    };
  }

  String _roleLabel(ParentRole role) {
    return switch (role) {
      ParentRole.mother => 'Mother',
      ParentRole.father => 'Father',
      ParentRole.unspecified => 'Unspecified',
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
    final parent = _selectedParent;

    if (parent == null) {
      _showError('Please select a parent.');
      return;
    }

    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final now = DateTime.now();

    final relationship = ParentRelationship(
      id: '${widget.child.id}_${parent.id}_${now.microsecondsSinceEpoch}',
      familyId: widget.child.familyId,
      parentId: parent.id,
      childId: widget.child.id,
      type: _type,
      role: _role,
      confidence: _confidence,
      createdAt: now,
      updatedAt: now,
    );

    try {
      final command = ref.read(createParentRelationshipProvider);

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

      _showError('Unable to add parent: $error');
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
    final message = errors.map((error) => error.message).join('\n');

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cannot add parent'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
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
      title: const Text('Add Parent'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add a parent for ${widget.child.name}.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),

              PersonSelector(
                people: widget.people,
                excludePersonId: widget.child.id,
                label: 'Parent',
                hint: 'Select parent',
                selectedPersonId: _selectedParent?.id,
                onChanged: (person) {
                  setState(() {
                    _selectedParent = person;
                  });
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<ParentRelationshipType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Relationship type',
                  border: OutlineInputBorder(),
                ),
                items: ParentRelationshipType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_typeLabel(type)),
                  );
                }).toList(),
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

              DropdownButtonFormField<ParentRole>(
                initialValue: _role,
                decoration: const InputDecoration(
                  labelText: 'Parent role',
                  border: OutlineInputBorder(),
                ),
                items: ParentRole.values.map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(_roleLabel(role)),
                  );
                }).toList(),
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _role = value;
                        });
                      },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<Confidence>(
                initialValue: _confidence,
                decoration: const InputDecoration(
                  labelText: 'Confidence',
                  border: OutlineInputBorder(),
                ),
                items: Confidence.values.map((confidence) {
                  return DropdownMenuItem(
                    value: confidence,
                    child: Text(_confidenceLabel(confidence)),
                  );
                }).toList(),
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
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.person_add),
          label: Text(_saving ? 'Adding...' : 'Add Parent'),
        ),
      ],
    );
  }
}