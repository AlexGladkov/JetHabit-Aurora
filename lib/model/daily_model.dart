// DailyEntity — records whether a habit was checked on a given date.
// timestamp is an ISO date string 'yyyy-MM-dd'.

class DailyModel {
  final String id;
  final String habitId;
  final String timestamp;
  final bool isChecked;

  const DailyModel({
    required this.id,
    required this.habitId,
    required this.timestamp,
    required this.isChecked,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'timestamp': timestamp,
      'isChecked': isChecked ? 1 : 0,
    };
  }

  factory DailyModel.fromMap(Map<String, dynamic> map) {
    return DailyModel(
      id: map['id'] as String,
      habitId: map['habitId'] as String,
      timestamp: map['timestamp'] as String,
      isChecked: (map['isChecked'] as int) == 1,
    );
  }
}
