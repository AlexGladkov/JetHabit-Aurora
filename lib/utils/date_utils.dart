// Date utility helpers — replicate Kotlin utils (Date+Title.kt, Date+Utils.kt).

import 'package:intl/intl.dart';

String formatDateTitle(DateTime date) {
  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final targetDate = DateTime(date.year, date.month, date.day);

  final diff = targetDate.difference(todayDate).inDays;

  if (diff == 0) return 'Today';
  if (diff == -1) return 'Yesterday';
  if (diff == 1) return 'Tomorrow';

  return DateFormat('EEE, MMM d').format(date);
}

String dateToString(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}

DateTime stringToDate(String value) {
  return DateTime.parse(value);
}

bool isToday(DateTime date) {
  final now = DateTime.now();
  return date.year == now.year &&
      date.month == now.month &&
      date.day == now.day;
}

// Returns weekday ordinal matching Kotlin DayOfWeek.ordinal:
// Monday=0, Tuesday=1, ..., Sunday=6
int weekdayOrdinal(DateTime date) {
  // Dart: Monday=1..Sunday=7, convert to 0-based Monday-first
  return date.weekday - 1;
}

List<int> parseDaysToCheck(String raw) {
  final cleaned = raw.replaceAll('[', '').replaceAll(']', '');
  return cleaned
      .split(',')
      .map((s) => int.tryParse(s.trim()) ?? 0)
      .toList();
}
