import 'day_mode.dart';

/// What happened on one day: the chosen mode and the habits ticked off.
class DayLog {
  const DayLog({required this.date, this.mode, this.done = const {}});

  /// `YYYY-MM-DD`.
  final String date;

  /// Null until a mode is picked.
  final DayMode? mode;

  /// Ids of the habits ticked off.
  final Set<String> done;
}
