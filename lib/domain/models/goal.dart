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
  });

  final int id;
  final String title;
  final num target;

  /// What is counted, such as "workouts".
  final String unit;
  final String why;
  final num current;

  bool get isReached => current >= target;
  int get percent => math.min(100, (current / target * 100).round());

  Goal withCurrent(num current) => Goal(
    id: id,
    title: title,
    target: target,
    unit: unit,
    why: why,
    current: current,
  );
}

/// A ready-made goal that can be added with one tap.
class GoalIdea {
  const GoalIdea({
    required this.title,
    required this.target,
    required this.unit,
  });

  final String title;
  final int target;
  final String unit;
}
