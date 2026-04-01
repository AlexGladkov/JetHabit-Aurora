// Dialog to enter a numeric tracker value — mirrors CounterModalSheet.kt.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../component/theme.dart';

class TrackerValueDialog extends StatefulWidget {
  final String habitTitle;
  final String measurementLabel;
  final double? currentValue;
  final ValueChanged<double> onSave;

  const TrackerValueDialog({
    super.key,
    required this.habitTitle,
    required this.measurementLabel,
    this.currentValue,
    required this.onSave,
  });

  static Future<void> show({
    required BuildContext context,
    required String habitTitle,
    required String measurementLabel,
    double? currentValue,
    required ValueChanged<double> onSave,
  }) {
    return showDialog(
      context: context,
      builder: (_) => TrackerValueDialog(
        habitTitle: habitTitle,
        measurementLabel: measurementLabel,
        currentValue: currentValue,
        onSave: onSave,
      ),
    );
  }

  @override
  State<TrackerValueDialog> createState() => _TrackerValueDialogState();
}

class _TrackerValueDialogState extends State<TrackerValueDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentValue != null
          ? widget.currentValue!.toStringAsFixed(
              widget.currentValue! % 1 == 0 ? 0 : 1,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);
    return AlertDialog(
      backgroundColor: theme.colors.primaryBackground,
      title: Text(
        widget.habitTitle,
        style: theme.typography.toolbar.copyWith(color: theme.colors.primaryText),
      ),
      content: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
        ],
        decoration: InputDecoration(
          suffix: Text(
            widget.measurementLabel,
            style: theme.typography.caption.copyWith(
              color: theme.colors.secondaryText,
            ),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: theme.colors.tintColor),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: theme.colors.tintColor, width: 2),
          ),
        ),
        style: theme.typography.body.copyWith(color: theme.colors.primaryText),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(color: theme.colors.controlColor),
          ),
        ),
        TextButton(
          onPressed: () {
            final value = double.tryParse(_controller.text);
            if (value != null) {
              widget.onSave(value);
              Navigator.of(context).pop();
            }
          },
          child: Text(
            'Save',
            style: TextStyle(color: theme.colors.tintColor),
          ),
        ),
      ],
    );
  }
}
