import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/goal.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/item_icons.dart';
import '../../shared/widgets/list_widgets.dart';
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
      title: 'Goals',
      subtitle: 'Counted step by step in 2027',
      children: [
        PageColumns([
          PageColumn([
            AppCard(
              title: 'Your goals',
              end: goals.isEmpty
                  ? ''
                  : '${state.reachedCount} of ${goals.length} reached',
              onAdd: () => _openForm(context, viewModel),
              addLabel: 'Add a goal',
              child: goals.isEmpty
                  ? const EmptyText(
                      'Pick 3 to 5. Fewer goals get finished. Write your own, '
                      'or start from an idea.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpace.l,
                      children: [
                        for (final goal in goals)
                          _GoalRow(
                            key: ValueKey(goal.id),
                            goal: goal,
                            countsItself: state.habitOf(goal) != null,
                            onRaise: () => viewModel.raise(goal),
                            onLower: () => viewModel.lower(goal),
                            onTap: () => openGoal(context, goal.id),
                          ),
                      ],
                    ),
            ),
          ], width: 1.618),
          if (state.ideas.isNotEmpty)
            PageColumn([
              AppCard(
                title: 'Ideas from your projects',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpace.s,
                  children: [
                    for (final idea in state.ideas)
                      ListRow(
                        idea.title,
                        trailing: OutlinedButton(
                          onPressed: () => viewModel.addIdea(idea),
                          child: const Text('Add'),
                        ),
                      ),
                  ],
                ),
              ),
            ]),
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
}

/// Shows one goal.
void openGoal(BuildContext context, int id) =>
    openSheet(context, (context, ref) {
      final state = ref.watch(goalsViewModelProvider);
      final goal = state.goals.where((goal) => goal.id == id).firstOrNull;
      if (goal == null) return null;
      final habit = state.habitOf(goal);
      return SheetContent(
        title: goal.title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            AmountBar(current: goal.current, max: goal.target, unit: goal.unit),
            if (habit != null)
              Text(
                'Counts itself from ${habitName(habit.label)}.',
                style: AppText.small,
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
                style: TextButton.styleFrom(foregroundColor: AppColors.red),
                child: const Text('Delete'),
              ),
            ),
          ],
        ),
      );
    });

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    super.key,
    required this.goal,
    required this.countsItself,
    required this.onRaise,
    required this.onLower,
    required this.onTap,
  });

  final Goal goal;

  /// True when a habit counts it.
  final bool countsItself;
  final VoidCallback onRaise;
  final VoidCallback onLower;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWide = AppPage.isWide(context);
    final amount = goal.isReached
        ? 'Reached'
        : '${goal.current} of ${goal.target} ${goal.unit}'.trimRight();
    return Row(
      spacing: isWide ? AppSpace.l : AppSpace.m,
      children: [
        Expanded(
          child: ProgressLine(
            name: goal.title,
            percent: goal.percent,
            end: isWide ? amount : '',
            sub: isWide
                ? (countsItself ? 'Counts itself from your to-dos' : '')
                : countsItself
                ? '$amount, counts itself'
                : amount,
            onTap: onTap,
          ),
        ),
        Row(
          spacing: AppSpace.s,
          children: [
            RoundButton(
              icon: Icons.remove,
              label: 'Lower ${goal.title}',
              onTap: onLower,
            ),
            RoundButton(
              icon: Icons.add,
              label: 'Raise ${goal.title}',
              onTap: onRaise,
            ),
          ],
        ),
      ],
    );
  }
}
