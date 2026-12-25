import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../domain/catalogue/habits.dart' as catalogue;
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

  /// The kind of day that can give the most XP.
  DayMode get bestMode =>
      DayMode.values.reduce((a, b) => maxXpFor(b) > maxXpFor(a) ? b : a);

  bool isDone(Habit habit) => data.day.done.contains(habit.id);

  /// Habits that do not count today are shown faded.
  bool countsToday(Habit habit) => mode == null || habit.modes.contains(mode);

  /// Every habit once, under the first group it fits.
  Map<String, List<Habit>> get groups {
    List<Habit> where(bool Function(Habit) test) =>
        catalogue.habits.where((h) => !h.isEveryDay && test(h)).toList();
    return {
      '🌍 Every Day': catalogue.habits.where((h) => h.isEveryDay).toList(),
      '🔴 Work Day': where((h) => h.modes.contains(DayMode.work)),
      '🟢 Free Day': where(
        (h) =>
            h.modes.contains(DayMode.free) && !h.modes.contains(DayMode.work),
      ),
      '🟡 Exam Day Only': where(
        (h) => h.modes.length == 1 && h.modes.contains(DayMode.exam),
      ),
    };
  }
}

final habitsViewModelProvider = Provider.autoDispose<HabitsState>(
  (ref) => HabitsState(ref.watch(appControllerProvider)),
);
