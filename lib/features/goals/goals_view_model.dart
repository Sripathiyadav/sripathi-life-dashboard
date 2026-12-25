import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/catalogue/goal_ideas.dart';
import '../../domain/catalogue/habits.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/habit.dart';
import '../../domain/rules/numbers.dart';

/// Everything the Goals page shows.
class GoalsState {
  const GoalsState({required this.goals, this.formOpen = false});

  final List<Goal> goals;
  final bool formOpen;

  /// The habit that counts [goal], or null.
  Habit? habitOf(Goal goal) =>
      habits.where((habit) => habit.id == goal.habitId).firstOrNull;

  int get reachedCount => goals.where((goal) => goal.isReached).length;

  /// Ideas that are not a goal yet.
  List<GoalIdea> get ideas => [
    for (final idea in goalIdeas)
      if (!goals.any((goal) => goal.title == idea.title)) idea,
  ];
}

final goalsViewModelProvider =
    NotifierProvider.autoDispose<GoalsViewModel, GoalsState>(
      GoalsViewModel.new,
    );

class GoalsViewModel extends PageViewModel<GoalsState> {
  var _formOpen = false;

  @override
  GoalsState stateFor(AppData data) =>
      GoalsState(goals: data.goals, formOpen: _formOpen);

  void openForm() => _setForm(true);
  void closeForm() => _setForm(false);

  void _setForm(bool open) {
    _formOpen = open;
    refresh();
  }

  /// Adds the goal from the form. [target] is what was typed; anything that is
  /// not a number above 1 counts as 1.
  void addGoal({
    required String title,
    required String target,
    required String unit,
    required String why,
    String? habitId,
  }) {
    if (title.trim().isEmpty) return;
    _add(
      Goal(
        id: newId(ref),
        title: title.trim(),
        target: math.max(1, parseNumber(target) ?? 1),
        unit: unit.trim(),
        why: why.trim(),
        habitId: habitId,
      ),
    );
    closeForm();
  }

  void addIdea(GoalIdea idea) => _add(
    Goal(
      id: newId(ref),
      title: idea.title,
      target: idea.target,
      unit: idea.unit,
      habitId: idea.habitId,
    ),
  );

  /// By hand a goal stops at its target. Ticked habits may go beyond it.
  void raise(Goal goal) {
    if (goal.isReached) return;
    _replace(goal.copyWith(current: math.min(goal.target, goal.current + 1)));
  }

  void lower(Goal goal) =>
      _replace(goal.copyWith(current: math.max(0, goal.current - 1)));

  void delete(Goal goal) => _update(
    (goals) => [
      for (final g in goals)
        if (g.id != goal.id) g,
    ],
  );

  /// A habit already ticked today counts right away.
  void _add(Goal goal) {
    final habitId = goal.habitId;
    final started = habitId == null || !data.day.done.contains(habitId)
        ? goal
        : goal.copyWith(current: 1, countedOn: data.today);
    _update((goals) => [...goals, started]);
  }

  void _replace(Goal goal) =>
      _update((goals) => [for (final g in goals) g.id == goal.id ? goal : g]);

  void _update(List<Goal> Function(List<Goal> goals) change) =>
      update((data) => data.copyWith(goals: change(data.goals)));
}
