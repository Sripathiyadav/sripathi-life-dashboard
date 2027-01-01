/// A plan in the calendar.
class PlanEvent {
  const PlanEvent({
    required this.id,
    required this.title,
    required this.date,
    this.time = '',
    this.repeat = const {},
    this.done = false,
  });

  final int id;
  final String title;

  /// `YYYY-MM-DD`. A repeating plan starts on this day.
  final String date;

  /// `HH:MM`, or empty.
  final String time;

  /// Weekdays the plan repeats on: Monday is 0, Sunday is 6.
  final Set<int> repeat;

  /// Ticked off, so it is never late. Repeating plans are not ticked off.
  final bool done;

  PlanEvent copyWith({String? date, bool? done}) => PlanEvent(
    id: id,
    title: title,
    date: date ?? this.date,
    time: time,
    repeat: repeat,
    done: done ?? this.done,
  );
}

/// An exam or a project deadline, shown in the calendar but edited elsewhere.
class FixedDate {
  const FixedDate({
    required this.date,
    required this.title,
    required this.page,
  });

  final String date;
  final String title;

  /// The address of the page where it is edited.
  final String page;
}

/// One line of the list of what comes next: a [plan] or a [fixed] date.
class UpcomingItem {
  const UpcomingItem({required this.date, this.plan, this.fixed});

  /// The next day it happens.
  final String date;
  final PlanEvent? plan;
  final FixedDate? fixed;

  String get title => fixed?.title ?? plan?.title ?? '';
}
