// Create Habit screen — mirrors ComposeView.kt from original project.
// Supports REGULAR (checkbox) and TRACKER (numeric) habits.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../model/habit_model.dart';
import '../scopedmodel/habit_create_model.dart';

class CreateHabitScreen extends StatefulWidget {
  final HabitType initialType;

  const CreateHabitScreen({
    super.key,
    this.initialType = HabitType.regular,
  });

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  late final HabitCreateModel _model;

  static const _weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _model = ScopedModel.of<HabitCreateModel>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _model.reset();
      if (widget.initialType == HabitType.tracker) {
        _model.setType(HabitType.tracker);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return ScopedModelDescendant<HabitCreateModel>(
      builder: (context, child, model) {
        // Pop automatically after successful save
        if (model.savedSuccessfully) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pop();
          });
        }

        return Scaffold(
          backgroundColor: theme.colors.primaryBackground,
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.all(theme.shape.padding),
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'New habit',
                          style: theme.typography.heading.copyWith(
                            color: theme.colors.primaryText,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: theme.colors.primaryText),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),

                // Title field
                Text(
                  'Title',
                  style: theme.typography.body.copyWith(
                    color: theme.colors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  onChanged: model.setTitle,
                  enabled: !model.isSaving,
                  decoration: InputDecoration(
                    hintText: 'Enter habit name',
                    hintStyle: TextStyle(color: theme.colors.secondaryText),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: theme.colors.tintColor),
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: theme.colors.controlColor),
                    ),
                    suffixIcon: model.title.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: theme.colors.controlColor),
                            onPressed: () {
                              model.setTitle('');
                            },
                          )
                        : null,
                  ),
                  style: theme.typography.body.copyWith(
                    color: theme.colors.primaryText,
                  ),
                ),

                const SizedBox(height: 16),

                // Habit type selector
                Text(
                  'Habit type',
                  style: theme.typography.body.copyWith(
                    color: theme.colors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: HabitType.values.map((type) {
                    final selected = model.type == type;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selected
                                ? theme.colors.tintColor
                                : Colors.transparent,
                            side: BorderSide(color: theme.colors.tintColor),
                          ),
                          onPressed: () => model.setType(type),
                          child: Text(
                            type == HabitType.regular ? 'Regular' : 'Tracker',
                            style: TextStyle(
                              color: selected ? Colors.white : theme.colors.primaryText,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Measurement selector (only for TRACKER)
                if (model.type == HabitType.tracker) ...[
                  Text(
                    'Measurement',
                    style: theme.typography.body.copyWith(
                      color: theme.colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<Measurement>(
                    value: model.measurement,
                    isExpanded: true,
                    dropdownColor: theme.colors.primaryBackground,
                    onChanged: (v) {
                      if (v != null) model.setMeasurement(v);
                    },
                    items: Measurement.values.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          '${m.name[0].toUpperCase()}${m.name.substring(1)} (${m.label})',
                          style: theme.typography.body.copyWith(
                            color: theme.colors.primaryText,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Date range (only for REGULAR)
                if (model.type == HabitType.regular) ...[
                  Text(
                    'Active period',
                    style: theme.typography.body.copyWith(
                      color: theme.colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.colors.controlColor),
                          ),
                          onPressed: () => _pickDate(context, model, isStart: true),
                          child: Text(
                            model.startDate != null
                                ? _formatDate(model.startDate!)
                                : 'Start date',
                            style: TextStyle(color: theme.colors.primaryText),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.colors.controlColor),
                          ),
                          onPressed: () => _pickDate(context, model, isStart: false),
                          child: Text(
                            model.endDate != null
                                ? _formatDate(model.endDate!)
                                : 'End date',
                            style: TextStyle(color: theme.colors.primaryText),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Weekday selector
                  Text(
                    'Days of week',
                    style: theme.typography.body.copyWith(
                      color: theme.colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: List.generate(7, (i) {
                      final selected = model.selectedDays.contains(i);
                      return GestureDetector(
                        onTap: () => model.toggleDay(i),
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected
                                ? theme.colors.tintColor
                                : Colors.transparent,
                            border: Border.all(
                              color: selected
                                  ? theme.colors.tintColor
                                  : theme.colors.controlColor,
                            ),
                          ),
                          child: Text(
                            _weekdayLabels[i].substring(0, 1),
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : theme.colors.primaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),

                  // Good habit toggle
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Good habit',
                          style: theme.typography.body.copyWith(
                            color: theme.colors.primaryText,
                          ),
                        ),
                      ),
                      Switch(
                        value: model.isGood,
                        onChanged: model.setIsGood,
                        activeThumbColor: theme.colors.tintColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                // Save button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: model.title.isNotEmpty
                        ? theme.colors.tintColor
                        : theme.colors.tintColor.withValues(alpha: 0.3),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: model.isSaving || model.title.isEmpty
                      ? null
                      : () => model.save(),
                  child: model.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Add',
                          style: TextStyle(color: Colors.white),
                        ),
                ),

                const SizedBox(height: 12),

                // Cancel button
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: BorderSide(color: theme.colors.controlColor),
                  ),
                  onPressed: model.isSaving ? null : () => Navigator.of(context).pop(),
                  child: Text(
                    'Close',
                    style: TextStyle(color: theme.colors.primaryText),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    HabitCreateModel model, {
    required bool isStart,
  }) async {
    final initial = isStart
        ? (model.startDate ?? DateTime.now())
        : (model.endDate ?? DateTime.now().add(const Duration(days: 30)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      if (isStart) {
        model.setStartDate(picked);
      } else {
        model.setEndDate(picked);
      }
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
