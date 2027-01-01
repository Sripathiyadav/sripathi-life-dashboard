import 'dart:math' as math;

import '../catalogue/habits.dart';
import '../models/app_data.dart';
import '../models/daily_todo.dart';
import '../models/day_mode.dart';
import '../models/extra_todo.dart';
import '../models/habit.dart';
import 'dates.dart';
import 'goal_rules.dart';
import 'streak_rules.dart';
import 'work_day_rules.dart';

/// Run when the app opens and at midnight. Covers the days that were missed,
/// and starts the day in the mode you picked last.
AppData openDay(AppData data) {
  final covered = coverMissedDays(data);
  final mode = data.day.mode ?? data.lastMode;
  return covered.copyWith(day: data.day.withMode(mode), lastMode: mode);
}

/// Picking a mode counts for the streak. Ticks stay when the new mode has the
/// same habit. The others are taken back with their XP and goal days, so that
/// nothing counts twice.
///
/// Work also marks today as a work day, and changing it takes the mark away. A
/// day that only starts in Work, because it was the last mode, is not marked.
AppData chooseMode(AppData data, DayMode mode) {
  final next = habits
      .where((h) => data.day.done.contains(h.id) && !h.modes.contains(mode))
      .fold(data, toggleHabit);
  final chosen = countToday(
    next.copyWith(day: next.day.withMode(mode), lastMode: mode),
  );
  if (mode == DayMode.work) {
    return workDayOn(data, data.today) == null
        ? markWorkDay(chosen, data.today)
        : chosen; // it may be a half day
  }
  return data.day.mode == DayMode.work
      ? removeWorkDay(chosen, data.today)
      : chosen;
}

/// Ticks [habit] on or off, moves its XP in or out of the totals and counts
/// the goals that belong to it. A tick counts for the streak.
AppData toggleHabit(AppData data, Habit habit) {
  final wasDone = data.day.done.contains(habit.id);
  final change = wasDone ? -habit.xp : habit.xp;
  final week = weekKeyOf(data.today);
  final next = data.copyWith(
    day: data.day.copyWith(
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
  return wasDone ? next : countToday(next);
}

/// Changes the one main task of today. An empty task is never done.
AppData setMainTask(AppData data, String task) => data.copyWith(
  day: data.day.copyWith(
    mainTask: task.trim(),
    mainTaskDone: task.trim().isNotEmpty && data.day.mainTaskDone,
  ),
);

/// Ticks the main task on or off. A tick counts for the streak.
AppData toggleMainTask(AppData data) {
  final done = !data.day.mainTaskDone;
  final next = data.copyWith(day: data.day.copyWith(mainTaskDone: done));
  return done ? countToday(next) : next;
}

/// Adds a to-do that comes back every day.
AppData addDaily(AppData data, {required int id, required String text}) {
  if (text.trim().isEmpty) return data;
  // Two added within one millisecond still need their own ids.
  var freeId = id;
  while (data.dailies.any((daily) => daily.id == freeId)) {
    freeId++;
  }
  return data.copyWith(
    dailies: [
      ...data.dailies,
      DailyTodo(id: freeId, text: text.trim()),
    ],
  );
}

/// Ticks a daily to-do on or off for today. It gives no XP, but a tick counts
/// for the streak.
AppData toggleDaily(AppData data, DailyTodo daily) {
  final wasDone = data.day.done.contains(daily.tickId);
  final next = data.copyWith(
    day: data.day.copyWith(
      done: wasDone
          ? ({...data.day.done}..remove(daily.tickId))
          : {...data.day.done, daily.tickId},
    ),
  );
  return wasDone ? next : countToday(next);
}

/// Deletes a daily to-do and today's tick of it. The ticks of earlier days stay
/// where they are.
AppData deleteDaily(AppData data, DailyTodo daily) => data.copyWith(
  dailies: [
    for (final other in data.dailies)
      if (other.id != daily.id) other,
  ],
  day: data.day.copyWith(done: {...data.day.done}..remove(daily.tickId)),
);

/// The extra to-dos to show today: the open ones, no matter how old, and the
/// ones ticked off today.
List<ExtraTodo> extrasOf(AppData data) => [
  for (final extra in data.extras)
    if (!extra.isDone || extra.doneOn == data.today) extra,
];

/// Adds a to-do that stays until it is ticked off or deleted.
AppData addExtra(AppData data, {required int id, required String text}) {
  if (text.trim().isEmpty) return data;
  // Two added within one millisecond still need their own ids.
  var freeId = id;
  while (data.extras.any((extra) => extra.id == freeId)) {
    freeId++;
  }
  return data.copyWith(
    extras: [
      ...data.extras,
      ExtraTodo(id: freeId, text: text.trim()),
    ],
  );
}

/// Ticks an extra to-do on or off. It gives no XP, but a tick counts for the
/// streak.
AppData toggleExtra(AppData data, int id) {
  final next = data.copyWith(
    extras: [
      for (final extra in data.extras)
        extra.id == id
            ? ExtraTodo(
                id: id,
                text: extra.text,
                doneOn: extra.isDone ? '' : data.today,
              )
            : extra,
    ],
  );
  return next.extras.any((extra) => extra.id == id && extra.isDone)
      ? countToday(next)
      : next;
}

AppData deleteExtra(AppData data, int id) => data.copyWith(
  extras: [
    for (final extra in data.extras)
      if (extra.id != id) extra,
  ],
);
