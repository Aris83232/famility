import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/parent_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/confidence.dart';
import '../../domain/enums/parent_relationship_type.dart';
import '../../domain/enums/parent_role.dart';

class EditParentDialog extends ConsumerStatefulWidget {
  final ParentRelationship relationship;
  final Person parent;
  final Person child;

  const EditParentDialog({
    super.key,
    required this.relationship,
    required this.parent,
    required this.child,
  });

  @override
  ConsumerState<EditParentDialog> createState() =>
      _EditParentDialogState();
}

class _EditParentDialogState
    extends ConsumerState<EditParentDialog> {
  late ParentRelationshipType _type;
  late ParentRole _role;
  late Confidence _confidence;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _type = widget.relationship.type;
    _role = widget.relationship.role;
    _confidence = widget.relationship.confidence;
  }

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
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final relationship = ParentRelationship(
      id: widget.relationship.id,
      familyId: widget.relationship.familyId,
      parentId: widget.relationship.parentId,
      childId: widget.relationship.childId,
      type: _type,
      role: _role,
      confidence: _confidence,
      createdAt: widget.relationship.createdAt,
      updatedAt: DateTime.now(),
      deletedAt: widget.relationship.deletedAt,
    );

    try {
      final command =
          ref.read(updateParentRelationshipProvider);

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

      _showError(
        'Unable to update parent relationship: $error',
      );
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
          title: const Text(
            'Cannot update relationship',
          ),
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
      title: const Text(
        'Edit Parent Relationship',
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(widget.parent.name),
                subtitle: const Text('Parent'),
              ),
              const Icon(Icons.arrow_downward),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(widget.child.name),
                subtitle: const Text('Child'),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<
                  ParentRelationshipType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Relationship type',
                  border: OutlineInputBorder(),
                ),
                items:
                    ParentRelationshipType.values.map(
                  (type) {
                    return DropdownMenuItem<
                        ParentRelationshipType>(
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
              DropdownButtonFormField<ParentRole>(
                initialValue: _role,
                decoration: const InputDecoration(
                  labelText: 'Parent role',
                  border: OutlineInputBorder(),
                ),
                items: ParentRole.values.map(
                  (role) {
                    return DropdownMenuItem<ParentRole>(
                      value: role,
                      child: Text(
                        _roleLabel(role),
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
                items: Confidence.values.map(
                  (confidence) {
                    return DropdownMenuItem<Confidence>(
                      value: confidence,
                      child: Text(
                        _confidenceLabel(confidence),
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
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.save),
          label: Text(
            _saving ? 'Saving...' : 'Save Changes',
          ),
        ),
      ],
    );
  }
}