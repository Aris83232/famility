import 'package:flutter/material.dart';

import '../../domain/enums/date_precision.dart';
import '../../domain/enums/date_qualifier.dart';
import '../../domain/value_objects/family_date.dart';

class FamilyDateEditor extends StatefulWidget {
  final String label;
  final FamilyDate? initialValue;
  final ValueChanged<FamilyDate?> onChanged;

  const FamilyDateEditor({
    super.key,
    required this.label,
    this.initialValue,
    required this.onChanged,
  });

  @override
  State<FamilyDateEditor> createState() => _FamilyDateEditorState();
}

class _FamilyDateEditorState extends State<FamilyDateEditor> {
  late final TextEditingController _yearController;
  late final TextEditingController _monthController;
  late final TextEditingController _dayController;

  late DatePrecision _precision;
  late DateQualifier _qualifier;

  bool _isUnknown = false;

  @override
  void initState() {
    super.initState();

    final date = widget.initialValue;

    _yearController = TextEditingController(
      text: date?.year?.toString() ?? '',
    );

    _monthController = TextEditingController(
      text: date?.month?.toString() ?? '',
    );

    _dayController = TextEditingController(
      text: date?.day?.toString() ?? '',
    );

    _precision = date?.precision ?? DatePrecision.year;
    _qualifier = date?.qualifier ?? DateQualifier.exact;
    _isUnknown = date?.qualifier == DateQualifier.unknown;
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  void _notifyChanged() {
    if (_isUnknown) {
      widget.onChanged(const FamilyDate.unknown());
      return;
    }

    final year = int.tryParse(_yearController.text.trim());
    final month = int.tryParse(_monthController.text.trim());
    final day = int.tryParse(_dayController.text.trim());

    if (year == null && month == null && day == null) {
      widget.onChanged(null);
      return;
    }

    widget.onChanged(
      FamilyDate(
        year: year,
        month: month,
        day: day,
        precision: _precision,
        qualifier: _qualifier,
      ),
    );
  }

  void _setUnknown(bool value) {
    setState(() {
      _isUnknown = value;

      if (value) {
        _qualifier = DateQualifier.unknown;
      } else {
        _qualifier = DateQualifier.exact;
      }
    });

    _notifyChanged();
  }

  String _precisionLabel(DatePrecision precision) {
    switch (precision) {
      case DatePrecision.year:
        return 'Year';
      case DatePrecision.month:
        return 'Month';
      case DatePrecision.day:
        return 'Day';
    }
  }

  String _qualifierLabel(DateQualifier qualifier) {
    switch (qualifier) {
      case DateQualifier.exact:
        return 'Exact';
      case DateQualifier.approximate:
        return 'Approximate';
      case DateQualifier.before:
        return 'Before';
      case DateQualifier.after:
        return 'After';
      case DateQualifier.unknown:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date unknown'),
              value: _isUnknown,
              onChanged: _setUnknown,
            ),
            if (!_isUnknown) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<DatePrecision>(
                initialValue: _precision,
                decoration: const InputDecoration(
                  labelText: 'Precision',
                  border: OutlineInputBorder(),
                ),
                items: DatePrecision.values.map((precision) {
                  return DropdownMenuItem<DatePrecision>(
                    value: precision,
                    child: Text(_precisionLabel(precision)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _precision = value;
                  });

                  _notifyChanged();
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<DateQualifier>(
                initialValue: _qualifier == DateQualifier.unknown
                    ? DateQualifier.exact
                    : _qualifier,
                decoration: const InputDecoration(
                  labelText: 'Date qualifier',
                  border: OutlineInputBorder(),
                ),
                items: DateQualifier.values
                    .where(
                      (qualifier) => qualifier != DateQualifier.unknown,
                    )
                    .map((qualifier) {
                  return DropdownMenuItem<DateQualifier>(
                    value: qualifier,
                    child: Text(_qualifierLabel(qualifier)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _qualifier = value;
                  });

                  _notifyChanged();
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Year',
                        hintText: 'YYYY',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => _notifyChanged(),
                    ),
                  ),
                  if (_precision != DatePrecision.year) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _monthController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Month',
                          hintText: 'MM',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _notifyChanged(),
                      ),
                    ),
                  ],
                  if (_precision == DatePrecision.day) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _dayController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Day',
                          hintText: 'DD',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _notifyChanged(),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}