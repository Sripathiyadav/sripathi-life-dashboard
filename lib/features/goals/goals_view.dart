import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/habit.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'goal_form.dart';
import 'goals_view_model.dart';

/// The goals of the year, counted up step by step.
class GoalsView extends ConsumerWidget {
  const GoalsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(goalsViewModelProvider);
    final viewModel = ref.read(goalsViewModelProvider.notifier);
    final goals = state.goals;

    return AppPage(
      title: '2027 Goals',
      subtitle: goals.isEmpty
          ? 'Pick 3 to 5. Fewer goals get finished.'
          : '${state.reachedCount} of ${goals.length} reached',
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          for (final goal in goals)
            Spot.medium(
              _GoalWidget(
                goal: goal,
                habit: state.habitOf(goal),
                onRaise: () => viewModel.raise(goal),
                onLower: () => viewModel.lower(goal),
                onTap: () => _open(context, goal),
              ),
            ),
          Spot.medium(
            HomeWidget(
              title: goals.isEmpty ? '🎯 No goals yet' : '🎯 New goal',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Expanded(
                    child: GlanceText('Write your own, or start from an idea.'),
                  ),
                  FilledButton(
                    onPressed: () => _openForm(context, viewModel),
                    child: const Text('+ Add a goal'),
                  ),
                ],
              ),
            ),
          ),
          if (state.ideas.isNotEmpty)
            Spot.medium(
              HomeWidget(
                title: '💡 Ideas from your projects',
                onTap: () => _openIdeas(context, viewModel),
                child: FitRows(
                  rows: [for (final idea in state.ideas) GlanceRow(idea.title)],
                ),
              ),
            ),
        ]),
      ],
    );
  }

  void _openForm(BuildContext context, GoalsViewModel viewModel) => openSheet(
    context,
    (context, _) => SheetContent(
      title: 'New goal',
      child: GoalForm(
        onAdd: viewModel.addGoal,
        onClose: () => Navigator.pop(context),
      ),
    ),
  );

  void _openIdeas(BuildContext context, GoalsViewModel viewModel) =>
      openSheet(context, (_, ref) {
        final ideas = ref.watch(goalsViewModelProvider).ideas;
        if (ideas.isEmpty) return null;
        return SheetContent(
          title: 'Ideas from your projects',
          child: Column(
            children: [
              for (final idea in ideas)
                Row(
                  children: [
                    Expanded(child: Text(idea.title, style: AppText.body)),
                    TextButton(
                      onPressed: () => viewModel.addIdea(idea),
                      child: const Text('+ Add'),
                    ),
                  ],
                ),
            ],
          ),
        );
      });

  void _open(BuildContext context, Goal opened) => openSheet(context, (
    context,
    ref,
  ) {
    final state = ref.watch(goalsViewModelProvider);
    final goal = state.goals.where((goal) => goal.id == opened.id).firstOrNull;
    if (goal == null) return null;
    final habit = state.habitOf(goal);
    return SheetContent(
      title: goal.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          XpBar(
            current: goal.current,
            max: goal.target,
            unit: goal.unit,
            color: goal.isReached ? AppColors.green : AppColors.accent,
          ),
          if (habit != null)
            Text(
              '${habit.icon} counts itself from ${habit.label}',
              style: AppText.small.copyWith(color: AppColors.greenLight),
            ),
          if (goal.why.isNotEmpty) Text(goal.why, style: AppText.body),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                if (await confirmDelete(context, 'Delete "${goal.title}"?')) {
                  ref.read(goalsViewModelProvider.notifier).delete(goal);
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.redLight),
              child: const Text('Delete'),
            ),
          ),
        ],
      ),
    );
  });
}

class _GoalWidget extends StatelessWidget {
  const _GoalWidget({
    required this.goal,
    required this.habit,
    required this.onRaise,
    required this.onLower,
    required this.onTap,
  });

  final Goal goal;
  final Habit? habit;
  final VoidCallback onRaise;
  final VoidCallback onLower;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final habit = this.habit;
    return ItemWidget(
      onTap: onTap,
      leading: ProgressRing(
        percent: goal.percent,
        done: goal.isReached,
        color: goal.isReached ? AppColors.green : AppColors.accent,
      ),
      title: goal.title,
      lines: [
        ('${goal.current} / ${goal.target} ${goal.unit}', null),
        if (habit != null)
          ('${habit.icon} counts itself', AppColors.greenLight),
      ],
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          IconButton.filled(
            onPressed: onRaise,
            tooltip: 'Raise ${goal.title}',
            icon: const Icon(Icons.add, size: 18),
          ),
          IconButton.outlined(
            onPressed: onLower,
            tooltip: 'Lower ${goal.title}',
            icon: const Icon(Icons.remove, size: 18),
          ),
        ],
      ),
    );
  }
}
