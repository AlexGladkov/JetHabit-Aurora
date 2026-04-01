import 'package:scoped_model/scoped_model.dart';
import 'package:uuid/uuid.dart';
import '../db/db_provider.dart';
import '../model/habit_model.dart';
import '../utils/date_utils.dart' as du;

class TrackerHabitItem {
  final String id;
  final String title;
  final Measurement measurement;
  final double? lastValue;
  final List<double> values;
  final List<String> dates;

  const TrackerHabitItem({
    required this.id,
    required this.title,
    required this.measurement,
    this.lastValue,
    this.values = const [],
    this.dates = const [],
  });
}

class HealthScopedModel extends Model {
  final DbProvider _db;
  final _uuid = const Uuid();

  HealthScopedModel(this._db);

  List<TrackerHabitItem> _habits = [];
  bool _isLoading = false;

  List<TrackerHabitItem> get habits => _habits;
  bool get isLoading => _isLoading;

  Future<void> loadTrackerHabits() async {
    _isLoading = true;
    notifyListeners();

    final db = await _db.database;
    final habitRows = await db.query(
      'HabitEntity',
      where: 'type = ?',
      whereArgs: ['tracker'],
    );

    final items = <TrackerHabitItem>[];
    for (final row in habitRows) {
      final habit = HabitModel.fromMap(row);

      // Load last 30 tracker entries sorted by date desc
      final trackerRows = await db.query(
        'TrackerEntity',
        where: 'habitId = ?',
        whereArgs: [habit.id],
        orderBy: 'timestamp ASC',
        limit: 30,
      );

      final values = trackerRows.map((r) => (r['value'] as num).toDouble()).toList();
      final dates = trackerRows.map((r) => r['timestamp'] as String).toList();

      items.add(TrackerHabitItem(
        id: habit.id,
        title: habit.title,
        measurement: habit.measurement,
        lastValue: values.isNotEmpty ? values.last : null,
        values: values,
        dates: dates,
      ));
    }

    _habits = items;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logTrackerValue(String habitId, double value) async {
    final db = await _db.database;
    final dateStr = du.dateToString(DateTime.now());

    final existing = await db.query(
      'TrackerEntity',
      where: 'habitId = ? AND timestamp = ?',
      whereArgs: [habitId, dateStr],
    );

    if (existing.isEmpty) {
      await db.insert('TrackerEntity', {
        'id': _uuid.v4(),
        'habitId': habitId,
        'timestamp': dateStr,
        'value': value,
      });
    } else {
      await db.update(
        'TrackerEntity',
        {'value': value},
        where: 'habitId = ? AND timestamp = ?',
        whereArgs: [habitId, dateStr],
      );
    }

    await loadTrackerHabits();
  }

  Future<List<Map<String, dynamic>>> getTrackerHistory(String habitId) async {
    final db = await _db.database;
    return db.query(
      'TrackerEntity',
      where: 'habitId = ?',
      whereArgs: [habitId],
      orderBy: 'timestamp DESC',
    );
  }
}
