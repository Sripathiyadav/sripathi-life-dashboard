import 'day_mode.dart';
import 'extra_todo.dart';

/// What happened on one day: the chosen mode, the habits ticked off, the
/// one main task and the extra to-dos.
class DayLog {
  const DayLog({
    required this.date,
    this.mode,
    this.done = const {},
    this.mainTask = '',
    this.mainTaskDone = false,
    this.extras = const [],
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

  /// To-dos of only this day, the oldest first.
  final List<ExtraTodo> extras;

  /// Whether something was ticked off, so that the day counts for the streak.
  bool get isActive =>
      done.isNotEmpty || mainTaskDone || extras.any((extra) => extra.done);

  DayLog copyWith({
    Set<String>? done,
    String? mainTask,
    bool? mainTaskDone,
    List<ExtraTodo>? extras,
  }) => DayLog(
    date: date,
    mode: mode,
    done: done ?? this.done,
    mainTask: mainTask ?? this.mainTask,
    mainTaskDone: mainTaskDone ?? this.mainTaskDone,
    extras: extras ?? this.extras,
  );

  /// The same day in another mode, or in none.
  DayLog withMode(DayMode? mode) => DayLog(
    date: date,
    mode: mode,
    done: done,
    mainTask: mainTask,
    mainTaskDone: mainTaskDone,
    extras: extras,
  );
}
