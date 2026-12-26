import 'dart:math' as math;

/// A goal for the year, counted up to [target].
class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.target,
    this.unit = '',
    this.why = '',
    this.current = 0,
    this.habitId,
    this.countedOn = '',
  });

  final int id;
  final String title;
  final num target;

  /// What is counted, such as "workouts".
  final String unit;
  final String why;
  final num current;

  /// The habit that counts this goal: ticking it adds 1, once a day. Null for
  /// a goal that is only counted by hand.
  final String? habitId;

  /// The last day the habit added 1, as `YYYY-MM-DD`, or empty.
  final String countedOn;

  bool get isReached => current >= target;
  int get percent => math.min(100, (current / target * 100).round());

  Goal copyWith({num? current, String? countedOn}) => Goal(
    id: id,
    title: title,
    target: target,
    unit: unit,
    why: why,
    current: current ?? this.current,
    habitId: habitId,
    countedOn: countedOn ?? this.countedOn,
  );
}

/// A ready-made goal that can be added with one tap.
class GoalIdea {
  const GoalIdea({
    required this.title,
    required this.target,
    required this.unit,
    this.habitId,
  });

  final String title;
  final int target;
  final String unit;

  /// The habit that counts this goal, or null.
  final String? habitId;
}
