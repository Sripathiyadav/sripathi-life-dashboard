import 'day_mode.dart';

/// What happened on one day: the chosen mode, the habits ticked off and the
/// one main task.
class DayLog {
  const DayLog({
    required this.date,
    this.mode,
    this.done = const {},
    this.mainTask = '',
    this.mainTaskDone = false,
  });

  /// `YYYY-MM-DD`.
  final String date;

  /// Null until a mode is picked.
  final DayMode? mode;

  /// Ids of the habits ticked off.
  final Set<String> done;

  /// The one thing that matters today, or empty.
  final String mainTask;
  final bool mainTaskDone;

  /// Whether a habit or the main task was ticked off.
  bool get isActive => done.isNotEmpty || mainTaskDone;

  DayLog copyWith({Set<String>? done, String? mainTask, bool? mainTaskDone}) =>
      DayLog(
        date: date,
        mode: mode,
        done: done ?? this.done,
        mainTask: mainTask ?? this.mainTask,
        mainTaskDone: mainTaskDone ?? this.mainTaskDone,
      );

  /// The same day in another mode, or in none.
  DayLog withMode(DayMode? mode) => DayLog(
    date: date,
    mode: mode,
    done: done,
    mainTask: mainTask,
    mainTaskDone: mainTaskDone,
  );
}
