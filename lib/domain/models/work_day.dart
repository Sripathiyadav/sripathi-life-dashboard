/// A day you worked, for the days your visa allows.
class WorkDay {
  const WorkDay({required this.date, this.isHalf = false});

  /// `YYYY-MM-DD`. It is also the id, so a date can never count twice, not even
  /// when two devices add it.
  final String date;

  /// Up to 4 hours of work.
  final bool isHalf;

  double get days => isHalf ? 0.5 : 1;
}
