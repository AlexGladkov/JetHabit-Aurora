import 'package:scoped_model/scoped_model.dart';
import 'package:uuid/uuid.dart';
import '../db/db_provider.dart';
import '../model/habit_model.dart';
import '../model/project_model.dart';
import '../model/tracker_model.dart';
import '../utils/date_utils.dart' as du;

class DailyHabitItem {
  final String habitId;
  final String title;
  final bool isChecked;
  final HabitType type;
  final double? value;

  const DailyHabitItem({
    required this.habitId,
    required this.title,
    required this.isChecked,
    required this.type,
    this.value,
  });
}

class DailyScopedModel extends Model {
  final DbProvider _db;
  final _uuid = const Uuid();

  DailyScopedModel(this._db);

  DateTime _currentDate = DateTime.now();
  List<DailyHabitItem> _habits = [];
  List<ProjectModel> _projects = [];
  String? _selectedProjectId;
  bool _isLoading = false;

  DateTime get currentDate => _currentDate;
  List<DailyHabitItem> get habits => _habits;
  List<ProjectModel> get projects => _projects;
  String? get selectedProjectId => _selectedProjectId;
  bool get isLoading => _isLoading;

  bool get hasNextDay {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final currentNorm = DateTime(_currentDate.year, _currentDate.month, _currentDate.day);
    return currentNorm.isBefore(todayNorm);
  }

  String get currentDayTitle => du.formatDateTitle(_currentDate);

  Future<void> loadProjects() async {
    final db = await _db.database;
    final rows = await db.query('ProjectEntity');
    _projects = rows.map(ProjectModel.fromMap).toList();
    notifyListeners();
  }

  Future<void> loadHabitsForCurrentDate() async {
    _isLoading = true;
    notifyListeners();

    final db = await _db.database;
    final dateStr = du.dateToString(_currentDate);
    final currentWeekday = du.weekdayOrdinal(_currentDate);

    // Checked habit ids today
    final dailyRows = await db.query(
      'DailyEntity',
      where: 'timestamp = ? AND isChecked = 1',
      whereArgs: [dateStr],
    );
    final checkedHabitIds = dailyRows.map((r) => r['habitId'] as String).toSet();

    // Tracker values today
    final trackerRows = await db.query(
      'TrackerEntity',
      where: 'timestamp = ?',
      whereArgs: [dateStr],
    );
    final trackerMap = <String, double>{};
    for (final row in trackerRows) {
      trackerMap[row['habitId'] as String] = (row['value'] as num).toDouble();
    }

    final items = <DailyHabitItem>[];

    // REGULAR habits — filtered by weekday + date range
    final regularRows = await db.query(
      'HabitEntity',
      where: 'type = ?',
      whereArgs: ['regular'],
    );
    for (final row in regularRows) {
      final habit = HabitModel.fromMap(row);
      final days = du.parseDaysToCheck(habit.daysToCheck);
      if (!days.contains(currentWeekday)) continue;

      if (habit.startDate.isNotEmpty && habit.endDate.isNotEmpty) {
        try {
          final startDate = du.stringToDate(habit.startDate);
          final endDate = du.stringToDate(habit.endDate);
          final target = DateTime(_currentDate.year, _currentDate.month, _currentDate.day);
          final normStart = DateTime(startDate.year, startDate.month, startDate.day);
          final normEnd = DateTime(endDate.year, endDate.month, endDate.day);
          if (target.isBefore(normStart) || target.isAfter(normEnd)) continue;
        } catch (_) {
          // Skip if dates are unparseable
          continue;
        }
      }

      if (_selectedProjectId != null && habit.projectId != _selectedProjectId) {
        continue;
      }

      items.add(DailyHabitItem(
        habitId: habit.id,
        title: habit.title,
        isChecked: checkedHabitIds.contains(habit.id),
        type: HabitType.regular,
      ));
    }

    // TRACKER habits — shown every day
    final trackerHabitRows = await db.query(
      'HabitEntity',
      where: 'type = ?',
      whereArgs: ['tracker'],
    );
    for (final row in trackerHabitRows) {
      final habit = HabitModel.fromMap(row);
      if (_selectedProjectId != null && habit.projectId != _selectedProjectId) {
        continue;
      }
      items.add(DailyHabitItem(
        habitId: habit.id,
        title: habit.title,
        isChecked: trackerMap.containsKey(habit.id),
        type: HabitType.tracker,
        value: trackerMap[habit.id],
      ));
    }

    _habits = items;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> goToPreviousDay() async {
    _currentDate = _currentDate.subtract(const Duration(days: 1));
    await loadHabitsForCurrentDate();
  }

  Future<void> goToNextDay() async {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final nextDay = _currentDate.add(const Duration(days: 1));
    final nextNorm = DateTime(nextDay.year, nextDay.month, nextDay.day);
    if (!nextNorm.isAfter(todayNorm)) {
      _currentDate = nextDay;
      await loadHabitsForCurrentDate();
    }
  }

  Future<void> switchHabit(String habitId, bool newValue) async {
    final db = await _db.database;
    final dateStr = du.dateToString(_currentDate);

    final existing = await db.query(
      'DailyEntity',
      where: 'habitId = ? AND timestamp = ?',
      whereArgs: [habitId, dateStr],
    );

    if (existing.isEmpty) {
      await db.insert('DailyEntity', {
        'id': _uuid.v4(),
        'habitId': habitId,
        'timestamp': dateStr,
        'isChecked': newValue ? 1 : 0,
      });
    } else {
      await db.update(
        'DailyEntity',
        {'isChecked': newValue ? 1 : 0},
        where: 'habitId = ? AND timestamp = ?',
        whereArgs: [habitId, dateStr],
      );
    }
    await loadHabitsForCurrentDate();
  }

  Future<void> updateTrackerValue(String habitId, double value) async {
    final db = await _db.database;
    final dateStr = du.dateToString(_currentDate);

    final existing = await db.query(
      'TrackerEntity',
      where: 'habitId = ? AND timestamp = ?',
      whereArgs: [habitId, dateStr],
    );

    if (existing.isEmpty) {
      await db.insert('TrackerEntity', TrackerModel(
        id: _uuid.v4(),
        habitId: habitId,
        timestamp: dateStr,
        value: value,
      ).toMap());
    } else {
      await db.update(
        'TrackerEntity',
        {'value': value},
        where: 'habitId = ? AND timestamp = ?',
        whereArgs: [habitId, dateStr],
      );
    }
    await switchHabit(habitId, true);
  }

  Future<void> selectProject(String? projectId) async {
    _selectedProjectId = projectId;
    await loadHabitsForCurrentDate();
  }
}
