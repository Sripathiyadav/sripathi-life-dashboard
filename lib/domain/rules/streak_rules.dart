import 'dart:math' as math;

import '../models/app_data.dart';
import '../models/day_log.dart';
import '../models/skip_passes.dart';
import 'dates.dart';

/// Freeze days cover missed days, so the streak survives. They come back every
/// month.
const freezeDaysPerMonth = 2;

/// This many active days earn a skip pass, which also covers one missed day.
const daysPerSkipPass = 7;

/// What a missed day costs when no freeze day and no skip pass is left. The
/// streak never falls below 1.
const lostPerMissedDay = 1;

/// Freeze days left in the month of [day].
int freezeDaysLeft(List<String> frozenDays, String day) {
  final used = frozenDays.where((d) => monthOf(d) == monthOf(day)).length;
  return math.max(0, freezeDaysPerMonth - used);
}

/// Works through the days missed since the last active day. Each one uses a
/// freeze day of its own month, then a skip pass, and only then costs a day.
AppData coverMissedDays(AppData data) {
  if (data.lastActive.isEmpty || data.streak == 0) return data;
  final frozen = [...data.frozenDays];
  var passes = data.skipPasses.left;
  var lost = 0;
  final missed = daysBetween(data.lastActive, data.today) - 1;
  if (missed <= 0) return data;
  for (var i = 1; i <= missed; i++) {
    final day = addDays(data.lastActive, i);
    if (freezeDaysLeft(frozen, day) > 0) {
      frozen.add(day);
    } else if (passes > 0) {
      passes--;
    } else {
      lost++;
    }
  }
  return data.copyWith(
    frozenDays: frozen,
    skipPasses: SkipPasses(
      left: passes,
      // The week for the next pass starts again after a day that was lost.
      days: lost == 0 ? data.skipPasses.days : 0,
    ),
    streak: math.max(1, data.streak - lost * lostPerMissedDay),
    lastActive: addDays(data.today, -1),
  );
}

/// Counts today for the streak, once. A full week earns a skip pass.
AppData countToday(AppData data) {
  if (data.lastActive == data.today) return data;
  final activeYesterday = data.lastActive == addDays(data.today, -1);
  final days = data.skipPasses.days + 1;
  final earned = days >= daysPerSkipPass;
  return data.copyWith(
    streak: activeYesterday ? data.streak + 1 : 1,
    lastActive: data.today,
    skipPasses: SkipPasses(
      left: data.skipPasses.left + (earned ? 1 : 0),
      days: earned ? 0 : days,
    ),
  );
}

/// The days after the last active one, up to today.
List<String> daysSinceLastActive(AppData data) => data.lastActive.isEmpty
    ? [data.today]
    : [
        for (
          var day = addDays(data.lastActive, 1);
          day.compareTo(data.today) <= 0;
          day = addDays(day, 1)
        )
          day,
      ];

/// Counts the active ones of [days] that the streak doesn't know yet. That
/// happens when two devices were used without internet: the streak comes from
/// one of them, the days from both.
AppData continueStreak(AppData data, List<DayLog> days) {
  var next = data;
  for (final day in days) {
    final tickedExtra = data.extras.any((extra) => extra.doneOn == day.date);
    if (!day.isActive && !tickedExtra) continue;
    next = countToday(coverMissedDays(next.copyWith(day: day)));
  }
  return identical(next, data) ? data : next.copyWith(day: data.day);
}
