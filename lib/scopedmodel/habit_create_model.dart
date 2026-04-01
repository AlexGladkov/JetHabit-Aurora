import 'package:scoped_model/scoped_model.dart';
import 'package:uuid/uuid.dart';
import '../db/db_provider.dart';
import '../model/habit_model.dart';
import '../utils/date_utils.dart' as du;

class HabitCreateModel extends Model {
  final DbProvider _db;
  final _uuid = const Uuid();

  HabitCreateModel(this._db);

  String _title = '';
  HabitType _type = HabitType.regular;
  bool _isGood = true;
  Measurement _measurement = Measurement.kilograms;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSaving = false;
  bool _savedSuccessfully = false;
  // Selected weekdays (0=Mon..6=Sun)
  final Set<int> _selectedDays = {0, 1, 2, 3, 4, 5, 6};

  String get title => _title;
  HabitType get type => _type;
  bool get isGood => _isGood;
  Measurement get measurement => _measurement;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  bool get isSaving => _isSaving;
  bool get savedSuccessfully => _savedSuccessfully;
  Set<int> get selectedDays => Set.unmodifiable(_selectedDays);

  void setTitle(String value) {
    _title = value;
    notifyListeners();
  }

  void setType(HabitType value) {
    _type = value;
    notifyListeners();
  }

  void setIsGood(bool value) {
    _isGood = value;
    notifyListeners();
  }

  void setMeasurement(Measurement value) {
    _measurement = value;
    notifyListeners();
  }

  void setStartDate(DateTime? date) {
    _startDate = date;
    notifyListeners();
  }

  void setEndDate(DateTime? date) {
    _endDate = date;
    notifyListeners();
  }

  void toggleDay(int day) {
    if (_selectedDays.contains(day)) {
      _selectedDays.remove(day);
    } else {
      _selectedDays.add(day);
    }
    notifyListeners();
  }

  Future<bool> save() async {
    if (_title.trim().isEmpty) return false;

    _isSaving = true;
    notifyListeners();

    final now = DateTime.now();
    final startDate = _startDate ?? now;
    final endDate = _endDate ?? now.add(const Duration(days: 365));

    final sortedDays = _selectedDays.toList()..sort();
    final daysToCheckStr = sortedDays.join(',');

    final habitMap = {
      'id': _uuid.v4(),
      'title': _title.trim(),
      'isGood': _isGood ? 1 : 0,
      'startDate': du.dateToString(startDate),
      'endDate': du.dateToString(endDate),
      'daysToCheck': daysToCheckStr,
      'type': _type.name,
      'measurement': _measurement.name,
      'projectId': null,
    };

    final db = await _db.database;
    await db.insert('HabitEntity', habitMap);

    _isSaving = false;
    _savedSuccessfully = true;
    notifyListeners();
    return true;
  }

  void reset() {
    _title = '';
    _type = HabitType.regular;
    _isGood = true;
    _measurement = Measurement.kilograms;
    _startDate = null;
    _endDate = null;
    _isSaving = false;
    _savedSuccessfully = false;
    _selectedDays
      ..clear()
      ..addAll({0, 1, 2, 3, 4, 5, 6});
    notifyListeners();
  }
}
