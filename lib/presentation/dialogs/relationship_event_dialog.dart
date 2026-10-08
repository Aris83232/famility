import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/service_providers.dart';
import '../../domain/entities/relationship_event.dart';
import '../../domain/enums/confidence.dart';
import '../../domain/enums/date_precision.dart';
import '../../domain/enums/date_qualifier.dart';
import '../../domain/enums/relationship_event_type.dart';
import '../../domain/value_objects/family_date.dart';

class RelationshipEventDialog extends ConsumerStatefulWidget {
  final String relationshipId;
  final RelationshipEvent? event;

  const RelationshipEventDialog({
    super.key,
    required this.relationshipId,
    this.event,
  });

  bool get isEditing => event != null;

  @override
  ConsumerState<RelationshipEventDialog> createState() =>
      _RelationshipEventDialogState();
}

class _RelationshipEventDialogState
    extends ConsumerState<RelationshipEventDialog> {
  late RelationshipEventType _type;
  late Confidence _confidence;
  late DatePrecision _precision;
  late DateQualifier _qualifier;

  late TextEditingController _yearController;
  late TextEditingController _monthController;
  late TextEditingController _dayController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();

    final event = widget.event;

    _type = event?.type ?? RelationshipEventType.married;
    _confidence = event?.confidence ?? Confidence.unknown;

    _precision = event?.date?.precision ?? DatePrecision.year;
    _qualifier = event?.date?.qualifier ?? DateQualifier.exact;

    _yearController = TextEditingController(
      text: event?.date?.year?.toString() ?? '',
    );

    _monthController = TextEditingController(
      text: event?.date?.month?.toString() ?? '',
    );

    _dayController = TextEditingController(
      text: event?.date?.day?.toString() ?? '',
    );

    _notesController = TextEditingController(text: event?.notes ?? '');
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _eventTypeLabel(RelationshipEventType type) {
    return switch (type) {
      RelationshipEventType.engaged => 'Engaged',
      RelationshipEventType.married => 'Married',
      RelationshipEventType.separated => 'Separated',
      RelationshipEventType.reconciled => 'Reconciled',
      RelationshipEventType.divorced => 'Divorced',
      RelationshipEventType.annulled => 'Annulled',
      RelationshipEventType.widowed => 'Widowed',
      RelationshipEventType.ended => 'Ended',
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

  String _precisionLabel(DatePrecision precision) {
    return switch (precision) {
      DatePrecision.year => 'Year',
      DatePrecision.month => 'Month',
      DatePrecision.day => 'Day',
    };
  }

  String _qualifierLabel(DateQualifier qualifier) {
    return switch (qualifier) {
      DateQualifier.exact => 'Exact',
      DateQualifier.approximate => 'Approximate',
      DateQualifier.before => 'Before',
      DateQualifier.after => 'After',
      DateQualifier.unknown => 'Unknown',
    };
  }

  int? _parseInt(String value) {
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      return null;
    }

    return int.tryParse(trimmed);
  }

  String? _validateDate() {
    final year = _parseInt(_yearController.text);
    final month = _parseInt(_monthController.text);
    final day = _parseInt(_dayController.text);

    if (year == null && month == null && day == null) {
      return null;
    }

    if (year != null && (year < 1 || year > 9999)) {
      return 'Year must be between 1 and 9999.';
    }

    if (month != null && (month < 1 || month > 12)) {
      return 'Month must be between 1 and 12.';
    }

    if (day != null && (day < 1 || day > 31)) {
      return 'Day must be between 1 and 31.';
    }

    if (_precision == DatePrecision.month && (year == null || month == null)) {
      return 'Month precision requires both year and month.';
    }

    if (_precision == DatePrecision.day &&
        (year == null || month == null || day == null)) {
      return 'Day precision requires year, month, and day.';
    }

    return null;
  }

  FamilyDate? _buildDate() {
    final year = _parseInt(_yearController.text);
    final month = _parseInt(_monthController.text);
    final day = _parseInt(_dayController.text);

    if (year == null && month == null && day == null) {
      return null;
    }

    return FamilyDate(
      year: year,
      month: month,
      day: day,
      precision: _precision,
      qualifier: _qualifier,
    );
  }

  Future<void> _save() async {
    final dateError = _validateDate();

    if (dateError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(dateError)));
      return;
    }

    final now = DateTime.now();
    final existing = widget.event;

    final event = RelationshipEvent(
      id:
          existing?.id ??
          '${widget.relationshipId}_${now.microsecondsSinceEpoch}',
      relationshipId: widget.relationshipId,
      type: _type,
      date: _buildDate(),
      confidence: _confidence,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (existing == null) {
        await ref.read(createRelationshipEventProvider).execute(event);
      } else {
        await ref.read(updateRelationshipEventProvider).execute(event);
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save relationship event: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Edit Relationship Event' : 'Add Relationship Event',
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<RelationshipEventType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Event Type',
                  border: OutlineInputBorder(),
                ),
                items: RelationshipEventType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_eventTypeLabel(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _type = value;
                    });
                  }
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
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _confidence = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Date',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Year',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _monthController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Month',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _dayController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Day',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<DatePrecision>(
                initialValue: _precision,
                decoration: const InputDecoration(
                  labelText: 'Date Precision',
                  border: OutlineInputBorder(),
                ),
                items: DatePrecision.values.map((precision) {
                  return DropdownMenuItem(
                    value: precision,
                    child: Text(_precisionLabel(precision)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _precision = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<DateQualifier>(
                initialValue: _qualifier,
                decoration: const InputDecoration(
                  labelText: 'Date Qualifier',
                  border: OutlineInputBorder(),
                ),
                items: DateQualifier.values.map((qualifier) {
                  return DropdownMenuItem(
                    value: qualifier,
                    child: Text(_qualifierLabel(qualifier)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _qualifier = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.isEditing ? 'Save Changes' : 'Add Event'),
        ),
      ],
    );
  }
}
