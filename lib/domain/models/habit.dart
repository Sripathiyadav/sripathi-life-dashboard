import 'day_mode.dart';

/// One thing to tick off, and the XP it earns.
class Habit {
  const Habit({
    required this.id,
    required this.label,
    required this.xp,
    required this.modes,
    required this.note,
  });

  /// Saved with your progress, so never change the id of an existing habit.
  final String id;
  final String label;
  final int xp;

  /// The kinds of day this habit belongs to.
  final Set<DayMode> modes;
  final String note;

  bool get isEveryDay => modes.length == DayMode.values.length;
}
