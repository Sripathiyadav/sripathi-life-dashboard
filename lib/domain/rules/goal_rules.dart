import 'dart:math' as math;

import '../models/goal.dart';

/// Counts the goals of a habit that was ticked, or takes the 1 back when it
/// was unticked. A habit counts once a day, however often it is ticked.
List<Goal> countHabit(
  List<Goal> goals, {
  required String habitId,
  required String today,
  required bool ticked,
}) => [
  for (final goal in goals)
    if (goal.habitId != habitId || (goal.countedOn == today) == ticked)
      goal
    else if (ticked)
      goal.copyWith(current: goal.current + 1, countedOn: today)
    else
      goal.copyWith(current: math.max(0, goal.current - 1), countedOn: ''),
];
