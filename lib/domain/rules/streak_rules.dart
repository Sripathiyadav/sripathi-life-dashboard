import 'dart:math' as math;

import 'dates.dart';

/// A joker covers one missed day, so the streak survives.
const jokersPerMonth = 2;

/// Jokers left in the month of [day].
int jokersLeft(List<String> jokerDays, String day) {
  final month = day.substring(0, 7);
  final used = jokerDays.where((d) => d.startsWith(month)).length;
  return math.max(0, jokersPerMonth - used);
}

/// The days missed between [lastActive] and [today] that jokers cover.
///
/// Empty when nothing was missed. Null when there are too few jokers, which
/// ends the streak. Each missed day uses a joker of its own month.
List<String>? coverMissedDays(
  String lastActive,
  String today,
  List<String> jokerDays,
) {
  final covered = <String>[];
  for (var i = 1; i < daysBetween(lastActive, today); i++) {
    final day = addDays(lastActive, i);
    if (jokersLeft([...jokerDays, ...covered], day) == 0) return null;
    covered.add(day);
  }
  return covered;
}
