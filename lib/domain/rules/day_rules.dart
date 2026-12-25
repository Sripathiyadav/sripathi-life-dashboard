import 'dart:math' as math;

import '../catalogue/habits.dart';
import '../models/app_data.dart';
import '../models/day_log.dart';
import '../models/day_mode.dart';
import '../models/habit.dart';
import 'dates.dart';
import 'goal_rules.dart';
import 'streak_rules.dart';

/// Run when the app opens and at midnight. Jokers cover the days missed since
/// the last active day; without enough jokers the streak goes back to 0.
AppData openDay(AppData data) {
  if (data.lastActive.isEmpty || data.streak == 0) return data;
  final covered = coverMissedDays(data.lastActive, data.today, data.jokerDays);
  if (covered == null) return data.copyWith(streak: 0);
  if (covered.isEmpty) return data;
  return data.copyWith(
    jokerDays: [...data.jokerDays, ...covered],
    lastActive: addDays(data.today, -1),
  );
}

/// Picking a mode counts for the streak. Another mode than before starts with a
/// fresh list.
AppData chooseMode(AppData data, DayMode mode) {
  var next = data;
  if (data.day.mode != mode) {
    next = _untickAll(data).copyWith(
      day: DayLog(date: data.today, mode: mode),
    );
  }
  if (data.lastActive != data.today) {
    final activeYesterday = data.lastActive == addDays(data.today, -1);
    next = next.copyWith(
      streak: activeYesterday ? data.streak + 1 : 1,
      lastActive: data.today,
    );
  }
  return next;
}

/// Ticks [habit] on or off, moves its XP in or out of the totals and counts
/// the goals that belong to it.
AppData toggleHabit(AppData data, Habit habit) {
  final wasDone = data.day.done.contains(habit.id);
  final change = wasDone ? -habit.xp : habit.xp;
  final week = weekKeyOf(data.today);
  return data.copyWith(
    day: DayLog(
      date: data.today,
      mode: data.day.mode,
      done: wasDone
          ? ({...data.day.done}..remove(habit.id))
          : {...data.day.done, habit.id},
    ),
    totalXp: math.max(0, data.totalXp + change),
    weekXp: {
      ...data.weekXp,
      week: math.max(0, (data.weekXp[week] ?? 0) + change),
    },
    goals: countHabit(
      data.goals,
      habitId: habit.id,
      today: data.today,
      ticked: !wasDone,
    ),
  );
}

/// Back to "pick your mode", with a fresh list.
AppData resetDay(AppData data) =>
    _untickAll(data).copyWith(day: DayLog(date: data.today));

/// Unticks every habit of today. Their XP and goal days go back too, so that
/// nothing counts twice when they are ticked again.
AppData _untickAll(AppData data) => habits
    .where((habit) => data.day.done.contains(habit.id))
    .fold(data, toggleHabit);
