// Habit detail / edit screen — mirrors DetailView.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../component/app_header.dart';
import '../db/db_provider.dart';
import '../model/habit_model.dart';
import '../scopedmodel/daily_model.dart';
import '../utils/date_utils.dart' as du;

class HabitDetailScreen extends StatefulWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  HabitModel? _habit;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHabit();
  }

  Future<void> _loadHabit() async {
    final db = ScopedModel.of<DbProvider>(context);
    final dbInstance = await db.database;
    final rows = await dbInstance.query(
      'HabitEntity',
      where: 'id = ?',
      whereArgs: [widget.habitId],
    );
    setState(() {
      _habit = rows.isNotEmpty ? HabitModel.fromMap(rows.first) : null;
      _isLoading = false;
    });
  }

  Future<void> _deleteHabit(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete habit'),
        content: const Text('Are you sure you want to delete this habit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final db = ScopedModel.of<DbProvider>(context);
      final dbInstance = await db.database;
      await dbInstance.delete(
        'HabitEntity',
        where: 'id = ?',
        whereArgs: [widget.habitId],
      );
      if (context.mounted) {
        // Reload daily list
        ScopedModel.of<DailyScopedModel>(context).loadHabitsForCurrentDate();
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: theme.colors.primaryBackground,
        body: Center(
          child: CircularProgressIndicator(color: theme.colors.tintColor),
        ),
      );
    }

    if (_habit == null) {
      return Scaffold(
        backgroundColor: theme.colors.primaryBackground,
        appBar: const AppHeader(title: 'Detail', showBack: true),
        body: Center(
          child: Text(
            'Habit not found',
            style: theme.typography.body.copyWith(color: theme.colors.secondaryText),
          ),
        ),
      );
    }

    final habit = _habit!;
    final days = du.parseDaysToCheck(habit.daysToCheck);
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Scaffold(
      backgroundColor: theme.colors.primaryBackground,
      appBar: AppHeader(
        title: 'Habit detail',
        showBack: true,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.colors.errorColor),
            onPressed: () => _deleteHabit(context),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(theme.shape.padding),
        children: [
          Text(
            habit.title,
            style: theme.typography.heading.copyWith(
              color: theme.colors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          _DetailRow(
            label: 'Type',
            value: habit.type == HabitType.regular ? 'Regular' : 'Tracker',
            theme: theme,
          ),
          _DetailRow(
            label: 'Good habit',
            value: habit.isGood ? 'Yes' : 'No',
            theme: theme,
          ),
          if (habit.type == HabitType.tracker)
            _DetailRow(
              label: 'Measurement',
              value: habit.measurement.label,
              theme: theme,
            ),
          if (habit.startDate.isNotEmpty)
            _DetailRow(label: 'Start date', value: habit.startDate, theme: theme),
          if (habit.endDate.isNotEmpty)
            _DetailRow(label: 'End date', value: habit.endDate, theme: theme),
          const SizedBox(height: 12),
          Text(
            'Active days',
            style: theme.typography.body.copyWith(color: theme.colors.secondaryText),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: List.generate(7, (i) {
              final active = days.contains(i);
              return Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? theme.colors.tintColor : Colors.transparent,
                  border: Border.all(
                    color: active ? theme.colors.tintColor : theme.colors.controlColor,
                  ),
                ),
                child: Text(
                  weekdayNames[i].substring(0, 1),
                  style: TextStyle(
                    color: active ? Colors.white : theme.colors.secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final JetHabitTheme theme;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.typography.body.copyWith(
                color: theme.colors.secondaryText,
              ),
            ),
          ),
          Text(
            value,
            style: theme.typography.body.copyWith(
              color: theme.colors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
