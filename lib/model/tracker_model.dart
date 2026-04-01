// TrackerEntity — a numeric measurement logged for a TRACKER habit on a date.
// value is a double (e.g. 72.5 kg).

class TrackerModel {
  final String id;
  final String habitId;
  final String timestamp;
  final double value;

  const TrackerModel({
    required this.id,
    required this.habitId,
    required this.timestamp,
    required this.value,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'timestamp': timestamp,
      'value': value,
    };
  }

  factory TrackerModel.fromMap(Map<String, dynamic> map) {
    return TrackerModel(
      id: map['id'] as String,
      habitId: map['habitId'] as String,
      timestamp: map['timestamp'] as String,
      value: (map['value'] as num).toDouble(),
    );
  }
}
