/// An event from the calendar of the iPhone. It can only be changed there.
class PhoneEvent {
  const PhoneEvent({
    required this.title,
    required this.date,
    this.until = '',
    this.time = '',
  });

  final String title;

  /// `YYYY-MM-DD`.
  final String date;

  /// The last day of an event over several days, or empty.
  final String until;

  /// `HH:MM`, or empty for a whole day.
  final String time;

  String get lastDay => until.isEmpty ? date : until;
}

/// A plan from Sri OS that was changed in the calendar of the iPhone.
class PhonePlanChange {
  const PhonePlanChange({
    required this.planId,
    this.title = '',
    this.date = '',
    this.time = '',
  });

  final int planId;

  /// Empty when the plan was deleted.
  final String title;
  final String date;
  final String time;

  bool get isDeleted => title.isEmpty;
}
