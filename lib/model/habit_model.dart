// Habit entity — maps to HabitEntity (Room) from original project.
// HabitType: REGULAR = checkbox habit, TRACKER = numeric metric habit.
// daysToCheck stored as comma-separated weekday ordinals (0=Mon..6=Sun).

enum HabitType { regular, tracker }

enum Measurement { kilograms, kilometers, grams, calories, centimeters }

extension MeasurementLabel on Measurement {
  String get label {
    switch (this) {
      case Measurement.kilograms:
        return 'kg';
      case Measurement.kilometers:
        return 'km';
      case Measurement.grams:
        return 'g';
      case Measurement.calories:
        return 'cal';
      case Measurement.centimeters:
        return 'cm';
    }
  }

  static Measurement fromString(String value) {
    return Measurement.values.firstWhere(
      (m) => m.name == value,
      orElse: () => Measurement.kilograms,
    );
  }
}

class HabitModel {
  final String id;
  final String title;
  final bool isGood;
  final String startDate;
  final String endDate;
  final String daysToCheck;
  final HabitType type;
  final Measurement measurement;
  final String? projectId;

  const HabitModel({
    required this.id,
    required this.title,
    required this.isGood,
    required this.startDate,
    required this.endDate,
    required this.daysToCheck,
    this.type = HabitType.regular,
    this.measurement = Measurement.kilograms,
    this.projectId,
  });

  HabitModel copyWith({
    String? id,
    String? title,
    bool? isGood,
    String? startDate,
    String? endDate,
    String? daysToCheck,
    HabitType? type,
    Measurement? measurement,
    String? projectId,
  }) {
    return HabitModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isGood: isGood ?? this.isGood,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      daysToCheck: daysToCheck ?? this.daysToCheck,
      type: type ?? this.type,
      measurement: measurement ?? this.measurement,
      projectId: projectId ?? this.projectId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isGood': isGood ? 1 : 0,
      'startDate': startDate,
      'endDate': endDate,
      'daysToCheck': daysToCheck,
      'type': type.name,
      'measurement': measurement.name,
      'projectId': projectId,
    };
  }

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      id: map['id'] as String,
      title: map['title'] as String,
      isGood: (map['isGood'] as int) == 1,
      startDate: map['startDate'] as String,
      endDate: map['endDate'] as String,
      daysToCheck: map['daysToCheck'] as String,
      type: HabitType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => HabitType.regular,
      ),
      measurement: MeasurementLabel.fromString(
        map['measurement'] as String? ?? 'kilograms',
      ),
      projectId: map['projectId'] as String?,
    );
  }
}
