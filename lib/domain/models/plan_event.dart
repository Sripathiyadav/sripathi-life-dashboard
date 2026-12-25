/// A plan in the week calendar.
class PlanEvent {
  const PlanEvent({
    required this.id,
    required this.title,
    required this.date,
    this.time = '',
    this.repeat = const {},
  });

  final int id;
  final String title;

  /// `YYYY-MM-DD`. A repeating plan starts on this day.
  final String date;

  /// `HH:MM`, or empty.
  final String time;

  /// Weekdays the plan repeats on: Monday is 0, Sunday is 6.
  final Set<int> repeat;
}

/// An exam or a project deadline, shown in the calendar but edited elsewhere.
class FixedDate {
  const FixedDate({
    required this.date,
    required this.title,
    required this.color,
  });

  final String date;
  final String title;
  final int color;
}
