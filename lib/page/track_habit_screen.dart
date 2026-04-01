// TrackHabitScreen — log a measurement for a TRACKER habit.
// Mirrors TrackHabitScreen.kt from original project.

import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import '../component/theme.dart';
import '../component/app_header.dart';
import '../component/tracker_value_dialog.dart';
import '../db/db_provider.dart';
import '../model/habit_model.dart';
import '../scopedmodel/health_model.dart';

class TrackHabitScreen extends StatefulWidget {
  final String habitId;

  const TrackHabitScreen({super.key, required this.habitId});

  @override
  State<TrackHabitScreen> createState() => _TrackHabitScreenState();
}

class _TrackHabitScreenState extends State<TrackHabitScreen> {
  HabitModel? _habit;
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = ScopedModel.of<DbProvider>(context);
    final dbInstance = await db.database;

    final habitRows = await dbInstance.query(
      'HabitEntity',
      where: 'id = ?',
      whereArgs: [widget.habitId],
    );
    final trackerRows = await dbInstance.query(
      'TrackerEntity',
      where: 'habitId = ?',
      whereArgs: [widget.habitId],
      orderBy: 'timestamp DESC',
    );

    setState(() {
      _habit = habitRows.isNotEmpty ? HabitModel.fromMap(habitRows.first) : null;
      _history = trackerRows;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = JetHabitTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colors.primaryBackground,
      appBar: AppHeader(title: _habit?.title ?? 'Track', showBack: true),
      floatingActionButton: _habit != null
          ? FloatingActionButton(
              backgroundColor: theme.colors.tintColor,
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () => _showLogDialog(context),
            )
          : null,
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: theme.colors.tintColor),
            )
          : _history.isEmpty
              ? Center(
                  child: Text(
                    'No records yet. Tap + to log a value.',
                    style: theme.typography.body.copyWith(
                      color: theme.colors.secondaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.all(theme.shape.padding),
                  itemCount: _history.length,
                  separatorBuilder: (_, __) => Divider(
                    color: theme.colors.secondaryText.withValues(alpha: 0.3),
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final row = _history[index];
                    final value = (row['value'] as num).toDouble();
                    final date = row['timestamp'] as String;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        date,
                        style: theme.typography.body.copyWith(
                          color: theme.colors.primaryText,
                        ),
                      ),
                      trailing: Text(
                        '${value.toStringAsFixed(1)} ${_habit?.measurement.label ?? ''}',
                        style: theme.typography.body.copyWith(
                          color: theme.colors.tintColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> _showLogDialog(BuildContext context) async {
    if (_habit == null) return;
    await TrackerValueDialog.show(
      context: context,
      habitTitle: _habit!.title,
      measurementLabel: _habit!.measurement.label,
      onSave: (value) async {
        final healthModel = ScopedModel.of<HealthScopedModel>(context);
        await healthModel.logTrackerValue(_habit!.id, value);
        await _load();
      },
    );
  }
}
