import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/level.dart';
import '../../domain/rules/xp_rules.dart';

/// Everything the Habits page shows. There is nothing to change on it.
class HabitsState {
  const HabitsState(this.data);

  final AppData data;

  int get totalXp => data.totalXp;
  int get streak => data.streak;
  Level get level => levelFor(totalXp);

  /// Null at the top level.
  Level? get nextLevel => levelAfter(level);
  DayMode? get mode => data.day.mode;

  bool isDone(Habit habit) => data.day.done.contains(habit.id);

  int get xpToday => [
    for (final habit in mode == null ? const <Habit>[] : habitsFor(mode!))
      if (isDone(habit)) habit.xp,
  ].fold(0, (sum, xp) => sum + xp);
}

final habitsViewModelProvider = Provider.autoDispose<HabitsState>(
  (ref) => HabitsState(ref.watch(appControllerProvider)),
);
