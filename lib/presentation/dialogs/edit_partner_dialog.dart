import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/partner_relationship.dart';
import '../../domain/entities/person.dart';
import '../../domain/enums/confidence.dart';
import '../../domain/enums/partner_relationship_type.dart';

class EditPartnerDialog extends ConsumerStatefulWidget {
  final PartnerRelationship relationship;
  final Person person;
  final Person partner;

  const EditPartnerDialog({
    super.key,
    required this.relationship,
    required this.person,
    required this.partner,
  });

  @override
  ConsumerState<EditPartnerDialog> createState() =>
      _EditPartnerDialogState();
}

class _EditPartnerDialogState
    extends ConsumerState<EditPartnerDialog> {
  late PartnerRelationshipType _type;
  late Confidence _confidence;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _type = widget.relationship.type;
    _confidence = widget.relationship.confidence;
  }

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
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final relationship = PartnerRelationship(
      id: widget.relationship.id,
      familyId: widget.relationship.familyId,
      personAId: widget.relationship.personAId,
      personBId: widget.relationship.personBId,
      type: _type,
      confidence: _confidence,
      createdAt: widget.relationship.createdAt,
      updatedAt: DateTime.now(),
      deletedAt: widget.relationship.deletedAt,
    );

    try {
      final command =
          ref.read(updatePartnerRelationshipProvider);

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
        'Unable to update partner relationship: $error',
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
          title: const Text('Cannot update relationship'),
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
      title: const Text('Edit Partner Relationship'),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(widget.person.name),
              subtitle: const Text('Person'),
            ),
            const Icon(Icons.favorite),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(widget.partner.name),
              subtitle: const Text('Partner'),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<
                PartnerRelationshipType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Relationship type',
                border: OutlineInputBorder(),
              ),
              items: PartnerRelationshipType.values.map(
                (type) {
                  return DropdownMenuItem<
                      PartnerRelationshipType>(
                    value: type,
                    child: Text(_typeLabel(type)),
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