import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/habit.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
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
    final ideas = state.ideas;

    return AppPage(
      title: '2027 Goals',
      subtitle: goals.isEmpty
          ? 'Pick 3 to 5. Fewer goals get finished.'
          : '${state.reachedCount} of ${goals.length} reached',
      firstColumn: [
        if (goals.isEmpty && !state.formOpen)
          const EmptyState(
            emoji: '🎯',
            title: 'No goals yet',
            subtitle: 'Write your own, or start from an idea below',
          ),
        for (final goal in goals)
          _GoalCard(
            goal: goal,
            habit: state.habitOf(goal),
            onRaise: () => viewModel.raise(goal),
            onLower: () => viewModel.lower(goal),
            onDelete: () => viewModel.delete(goal),
          ),
      ],
      secondColumn: [
        if (state.formOpen)
          GoalForm(onAdd: viewModel.addGoal, onCancel: viewModel.closeForm)
        else
          FilledButton(
            onPressed: viewModel.openForm,
            child: const Text('+ Add a goal'),
          ),
        if (ideas.isNotEmpty)
          AppCard(
            label: 'Ideas from your projects',
            child: Column(
              children: [
                for (final idea in ideas)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          idea.title,
                          style: AppText.small.copyWith(
                            color: AppColors.textSoft,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => viewModel.addIdea(idea),
                        child: const Text('+ Add'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.habit,
    required this.onRaise,
    required this.onLower,
    required this.onDelete,
  });

  final Goal goal;
  final Habit? habit;
  final VoidCallback onRaise;
  final VoidCallback onLower;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final habit = this.habit;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            spacing: 8,
            children: [
              ProgressRing(
                percent: goal.percent,
                done: goal.isReached,
                color: goal.isReached ? AppColors.green : AppColors.accent,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.title, style: AppText.strong),
                    Text(
                      '${goal.current} / ${goal.target} ${goal.unit}',
                      style: AppText.small,
                    ),
                    if (habit != null)
                      Text(
                        '${habit.icon} counts itself from ${habit.label}',
                        style: AppText.small.copyWith(
                          color: AppColors.greenLight,
                        ),
                      ),
                    if (goal.why.isNotEmpty)
                      Text(goal.why, style: AppText.small),
                  ],
                ),
              ),
              IconButton.outlined(
                onPressed: onLower,
                tooltip: 'Lower ${goal.title}',
                icon: const Icon(Icons.remove, size: 18),
              ),
              IconButton.filled(
                onPressed: onRaise,
                tooltip: 'Raise ${goal.title}',
                icon: const Icon(Icons.add, size: 18),
              ),
            ],
          ),
          TextButton(
            onPressed: () async {
              if (await confirmDelete(context, 'Delete "${goal.title}"?')) {
                onDelete();
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.textFaint),
            child: const Text('delete'),
          ),
        ],
      ),
    );
  }
}
