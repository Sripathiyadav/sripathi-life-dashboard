import '../models/day_log.dart';
import '../models/weekly_review.dart';

/// What the ticked habits of the week add up to for [target].
num countedFor(WeeklyTarget target, List<DayLog> week) {
  num sum = 0;
  for (final day in week) {
    for (final habitId in day.done) {
      sum += target.countedBy[habitId] ?? 0;
    }
  }
  return sum;
}

/// "3" instead of "3.0", but "4.5" stays.
String numberText(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';
