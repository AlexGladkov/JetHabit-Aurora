import 'package:scoped_model/scoped_model.dart';
import '../db/db_provider.dart';
import '../model/habit_model.dart';
import '../utils/date_utils.dart' as du;

class HabitStatistics {
  final String id;
  final String title;
  final double completionRate;
  final int trackedDays;

  const HabitStatistics({
    required this.id,
    required this.title,
    required this.completionRate,
    required this.trackedDays,
  });
}

class StatisticsScopedModel extends Model {
  final DbProvider _db;

  StatisticsScopedModel(this._db);

  List<HabitStatistics> _statistics = [];
  bool _isLoading = false;
  bool _hasData = false;

  List<HabitStatistics> get statistics => _statistics;
  bool get isLoading => _isLoading;
  bool get hasData => _hasData;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final db = await _db.database;
    final habitRows = await db.query('HabitEntity');
    final habits = habitRows.map(HabitModel.fromMap).toList();

    final regularHabits = habits.where((h) => h.type == HabitType.regular).toList();

    if (regularHabits.isEmpty) {
      _hasData = false;
      _statistics = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final stats = <HabitStatistics>[];

    for (final habit in habits) {
      final startDate = habit.startDate.isNotEmpty
          ? du.stringToDate(habit.startDate)
          : today.subtract(const Duration(days: 30));
      final endDate = habit.endDate.isNotEmpty
          ? du.stringToDate(habit.endDate)
          : today.add(const Duration(days: 30));

      final days = du.parseDaysToCheck(habit.daysToCheck);

      int totalDays = 0;
      int trackedCount = 0;

      var current = DateTime(startDate.year, startDate.month, startDate.day);
      final end = DateTime(endDate.year, endDate.month, endDate.day);

      while (!current.isAfter(end) && !current.isAfter(today)) {
        if (habit.type == HabitType.regular) {
          final weekday = du.weekdayOrdinal(current);
          if (!days.contains(weekday)) {
            current = current.add(const Duration(days: 1));
            continue;
          }
        }

        totalDays++;
        final dateStr = du.dateToString(current);

        final checkedRows = await db.query(
          'DailyEntity',
          where: 'habitId = ? AND timestamp = ? AND isChecked = 1',
          whereArgs: [habit.id, dateStr],
        );
        if (checkedRows.isNotEmpty) trackedCount++;

        current = current.add(const Duration(days: 1));
      }

      final rate = totalDays > 0 ? trackedCount / totalDays : 0.0;
      stats.add(HabitStatistics(
        id: habit.id,
        title: habit.title,
        completionRate: rate,
        trackedDays: trackedCount,
      ));
    }

    _statistics = stats;
    _hasData = true;
    _isLoading = false;
    notifyListeners();
  }
}
