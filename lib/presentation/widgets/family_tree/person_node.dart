import 'package:flutter/material.dart';

import '../../../domain/enums/date_qualifier.dart';
import '../../../domain/tree_layout/tree_node.dart';
import '../../../domain/value_objects/family_date.dart';

class PersonNode extends StatelessWidget {
  final TreeNode node;

  final bool isSelected;
  final bool isUnresolved;

  final VoidCallback? onTap;

  const PersonNode({
    super.key,
    required this.node,
    this.isSelected = false,
    this.isUnresolved = false,
    this.onTap,
  });

  String get _name {
    final name = node.person.name.trim();

    return name.isEmpty ? 'Unknown person' : name;
  }

  bool get _isUnknown {
    return node.person.isUnknownPerson || _name == 'Unknown person';
  }

  String get _initial {
    if (_isUnknown) return '?';

    return _name.characters.first.toUpperCase();
  }

  String? _formatYear(FamilyDate? date) {
    if (date == null ||
        date.year == null ||
        date.qualifier == DateQualifier.unknown) {
      return null;
    }

    final year = date.year!;

    switch (date.qualifier) {
      case DateQualifier.exact:
        return '$year';

      case DateQualifier.approximate:
        return 'c. $year';

      case DateQualifier.before:
        return 'Before $year';

      case DateQualifier.after:
        return 'After $year';

      case DateQualifier.unknown:
        return null;
    }
  }

  String get _dateLabel {
    final birth = _formatYear(node.person.birthDate);

    final death = _formatYear(node.person.deathDate);

    if (birth != null && death != null) {
      return '$birth – $death';
    }

    if (birth != null) {
      return 'Born $birth';
    }

    if (death != null) {
      return 'Died $death';
    }

    return 'Dates not recorded';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final borderColor = isSelected
        ? colors.primary
        : isUnresolved
        ? colors.error
        : colors.outlineVariant;

    final backgroundColor = isSelected
        ? colors.primaryContainer
        : colors.surfaceContainerLow;

    final foregroundColor = isSelected
        ? colors.onPrimaryContainer
        : colors.onSurface;

    final avatarColor = isSelected ? colors.primary : colors.secondaryContainer;

    final avatarForeground = isSelected
        ? colors.onPrimary
        : colors.onSecondaryContainer;

    final semanticLabel = [
      _name,
      _dateLabel,
      if (_isUnknown) 'Unknown person placeholder',
      if (isUnresolved) 'Unresolved ancestry',
    ].join(', ');

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: borderColor,
        width: isSelected || isUnresolved ? 2 : 1,
      ),
    );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      selected: isSelected,
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox(
        width: node.width,
        height: node.height,
        child: Tooltip(
          message: semanticLabel,
          excludeFromSemantics: true,
          child: Material(
            color: backgroundColor,
            elevation: isSelected ? 3 : 1,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              customBorder: shape,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final showAvatar =
                        constraints.maxWidth >= 120 &&
                        constraints.maxHeight >= 40;

                    final showDates = constraints.maxHeight >= 48;

                    return Row(
                      children: [
                        if (showAvatar) ...[
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: avatarColor,
                            foregroundColor: avatarForeground,
                            child: Text(
                              _initial,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: ClipRect(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Flexible(
                                  child: Text(
                                    _name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: foregroundColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (showDates) ...[
                                  const SizedBox(height: 4),
                                  Flexible(
                                    child: Text(
                                      _dateLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: foregroundColor.withValues(
                                              alpha: 0.75,
                                            ),
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (isUnresolved && constraints.maxWidth >= 100) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: colors.error,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
