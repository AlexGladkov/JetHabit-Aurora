// HabitCardItem — daily habit row with checkbox or tracker value.
// Mirrors HabitCardItem.kt from original project.

import 'package:flutter/material.dart';
import '../model/habit_model.dart';
import '../component/theme.dart';

class HabitCardItem extends StatelessWidget {
  final String habitId;
  final String title;
  final bool isChecked;
  final HabitType type;
  final double? trackerValue;
  final String measurementLabel;
  final ValueChanged<bool>? onCheckedChange;
  final VoidCallback? onCardTap;
  final VoidCallback? onTrackerTap;

  const HabitCardItem({
    super.key,
    required this.habitId,
    required this.title,
    required this.isChecked,
    this.type = HabitType.regular,
    this.trackerValue,
    this.measurementLabel = '',
    this.onCheckedChange,
    this.onCardTap,
    this.onTrackerTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.shape.padding,
        vertical: theme.shape.padding / 2,
      ),
      child: Card(
        elevation: 2,
        color: theme.colors.primaryBackground,
        shape: RoundedRectangleBorder(borderRadius: theme.shape.cornerRadius),
        child: InkWell(
          borderRadius: theme.shape.cornerRadius,
          onTap: onCardTap,
          child: Padding(
            padding: EdgeInsets.all(theme.shape.padding),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.typography.body.copyWith(
                      color: theme.colors.primaryText,
                    ),
                  ),
                ),
                if (type == HabitType.regular)
                  Checkbox(
                    value: isChecked,
                    onChanged: onCheckedChange != null
                        ? (v) => onCheckedChange!(v ?? false)
                        : null,
                    activeColor: theme.colors.tintColor,
                  )
                else
                  _TrackerControl(
                    value: trackerValue,
                    measurementLabel: measurementLabel,
                    isChecked: isChecked,
                    tintColor: theme.colors.tintColor,
                    secondaryText: theme.colors.secondaryText,
                    bodyStyle: theme.typography.body,
                    captionStyle: theme.typography.caption,
                    onTap: onTrackerTap,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackerControl extends StatelessWidget {
  final double? value;
  final String measurementLabel;
  final bool isChecked;
  final Color tintColor;
  final Color secondaryText;
  final TextStyle bodyStyle;
  final TextStyle captionStyle;
  final VoidCallback? onTap;

  const _TrackerControl({
    this.value,
    required this.measurementLabel,
    required this.isChecked,
    required this.tintColor,
    required this.secondaryText,
    required this.bodyStyle,
    required this.captionStyle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null) ...[
          Text(
            '${value!.toStringAsFixed(value! % 1 == 0 ? 0 : 1)} $measurementLabel',
            style: captionStyle.copyWith(color: secondaryText),
          ),
          const SizedBox(width: 8),
        ],
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChecked
                  ? tintColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              border: Border.all(
                color: isChecked ? tintColor : secondaryText,
                width: 2,
              ),
            ),
            child: Icon(
              Icons.add,
              color: isChecked ? tintColor : secondaryText,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
