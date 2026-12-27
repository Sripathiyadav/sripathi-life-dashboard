import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/item_icons.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'habit_tile.dart';
import 'tick_row.dart';
import 'today_view_model.dart';

/// Today's to-dos, one line each. A tap on a line ticks it off; a tap on the
/// rest opens them with their notes.
class HabitsWidget extends StatelessWidget {
  const HabitsWidget({super.key, required this.state, required this.onToggle});

  final TodayState state;
  final HabitCallback onToggle;

  @override
  Widget build(BuildContext context) {
    if (state.mode == null) {
      return HomeWidget(
        title: "Today's to-dos",
        child: Center(
          child: Text(
            "Pick your mode to load today's tasks",
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.textFaint),
          ),
        ),
      );
    }
    final title =
        "Today's to-dos · ${state.doneCount}/${state.habits.length} done";
    return HomeWidget(
      title: state.allDone ? 'All done for today' : title,
      titleColor: state.allDone ? AppColors.done : null,
      trailing: Text(
        '${state.xpToday} / ${state.maxXp} XP',
        style: AppText.small,
      ),
      onTap: () => openSheet(
        context,
        (_, _) => SheetContent(
          title: "Today's to-dos",
          child: _WithNotes(onToggle: onToggle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          ProgressBar(
            percent: percentOf(state.xpToday, state.maxXp),
            color: AppColors.accent,
          ),
          Expanded(
            child: FitRows(
              minHeight: 26,
              maxHeight: 42,
              rows: [
                for (final habit in state.habits)
                  TickRow(
                    text: habit.label,
                    icon: ItemIcon(habitIcon(habit.id), size: 16),
                    end: '+${habit.xp}',
                    done: state.isDone(habit),
                    onTap: () => onToggle(habit),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The same list with the note of every habit.
class _WithNotes extends ConsumerWidget {
  const _WithNotes({required this.onToggle});

  final HabitCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayViewModelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final habit in state.habits)
          HabitTile(
            habit: habit,
            done: state.isDone(habit),
            onTap: () => onToggle(habit),
          ),
      ],
    );
  }
}
