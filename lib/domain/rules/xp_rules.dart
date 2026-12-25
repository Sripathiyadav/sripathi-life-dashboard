import 'dart:math' as math;

import '../catalogue/habits.dart';
import '../catalogue/levels.dart';
import '../models/day_mode.dart';
import '../models/habit.dart';
import '../models/level.dart';

/// The habits of a kind of day.
List<Habit> habitsFor(DayMode mode) => [
  for (final habit in habits)
    if (habit.modes.contains(mode)) habit,
];

/// The most XP a kind of day can give.
int maxXpFor(DayMode mode) =>
    habitsFor(mode).fold(0, (sum, habit) => sum + habit.xp);

/// The highest level reached with [xp].
Level levelFor(int xp) => levels.lastWhere((level) => xp >= level.minXp);

/// The level after [level], or null at the top.
Level? levelAfter(Level level) =>
    level == levels.last ? null : levels[levels.indexOf(level) + 1];

/// How full a bar is, from 0 to 100.
int percentOf(num value, num max) =>
    max <= 0 ? 0 : math.max(0, math.min(100, (value / max * 100).round()));

/// The grade for the XP of one week.
String weekGrade(int xp) {
  if (xp >= 800) return 'S';
  if (xp >= 600) return 'A';
  if (xp >= 400) return 'B';
  if (xp >= 200) return 'C';
  return 'D';
}
