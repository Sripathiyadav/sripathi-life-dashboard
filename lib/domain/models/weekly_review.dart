/// A number to reach every week, such as 3 applications.
class WeeklyTarget {
  const WeeklyTarget({
    required this.id,
    required this.label,
    required this.target,
    this.countedBy = const {},
    this.countsApplications = false,
  });

  final String id;
  final String label;
  final int target;

  /// The habits that count towards the target, by id, and how much one tick
  /// adds: 1 for a session, 1.5 for a study block of 90 minutes.
  final Map<String, num> countedBy;

  /// Also counts the applications sent on the Jobs page.
  final bool countsApplications;
}

/// The Sunday review of one week.
class WeeklyReview {
  const WeeklyReview({
    required this.weekKey,
    this.actuals = const {},
    this.whatWorked = '',
    this.whatBroke = '',
    this.nextWeekPriority = '',
    this.theme = '',
    this.badge = '',
    this.xpEarned = 0,
  });

  /// The Monday of the week, as `YYYY-MM-DD`.
  final String weekKey;

  /// What was typed for each [WeeklyTarget], by its id.
  final Map<String, String> actuals;
  final String whatWorked;
  final String whatBroke;
  final String nextWeekPriority;
  final String theme;
  final String badge;
  final int xpEarned;

  WeeklyReview copyWith({
    Map<String, String>? actuals,
    String? whatWorked,
    String? whatBroke,
    String? nextWeekPriority,
    String? theme,
    String? badge,
    int? xpEarned,
  }) => WeeklyReview(
    weekKey: weekKey,
    actuals: actuals ?? this.actuals,
    whatWorked: whatWorked ?? this.whatWorked,
    whatBroke: whatBroke ?? this.whatBroke,
    nextWeekPriority: nextWeekPriority ?? this.nextWeekPriority,
    theme: theme ?? this.theme,
    badge: badge ?? this.badge,
    xpEarned: xpEarned ?? this.xpEarned,
  );
}
