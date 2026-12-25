import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/habit.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'habit_tile.dart';
import 'today_view_model.dart';

/// Today's to-dos, one line each. A tap on a line ticks it off; a tap on the
/// rest opens them with their notes.
class HabitsWidget extends StatelessWidget {
  const HabitsWidget({super.key, required this.state, required this.onToggle});

  final TodayState state;
  final HabitCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final mode = state.mode;
    if (mode == null) {
      return HomeWidget(
        title: "Today's to-dos",
        child: Center(
          child: Text(
            "👆 Pick your mode to load today's tasks",
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.textFaint),
          ),
        ),
      );
    }
    final title =
        "Today's to-dos · ${state.doneCount}/${state.habits.length} done";
    return HomeWidget(
      title: state.allDone ? '✅ All done for today' : title,
      titleColor: state.allDone ? AppColors.greenLight : null,
      trailing: Text(
        '${state.xpToday} / ${state.maxXp} XP',
        style: AppText.small.copyWith(color: Color(mode.accentLight)),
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
            color: Color(mode.accent),
          ),
          Expanded(
            child: FitRows(
              minHeight: 26,
              maxHeight: 42,
              rows: [
                for (final habit in state.habits)
                  _HabitRow(
                    habit: habit,
                    mode: mode,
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

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.mode,
    required this.done,
    required this.onTap,
  });

  final Habit habit;
  final DayMode mode;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: done,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: double.infinity,
          child: Row(
            spacing: 10,
            children: [
              TickBox(done: done, color: Color(mode.accent)),
              Text(habit.icon, style: const TextStyle(fontSize: 14)),
              Expanded(
                child: Text(
                  habit.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(
                    fontSize: 14,
                    color: done ? AppColors.textFaint : null,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Text('+${habit.xp}', style: AppText.small),
            ],
          ),
        ),
      ),
    ),
  );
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
            mode: state.mode!,
            done: state.isDone(habit),
            onTap: () => onToggle(habit),
          ),
      ],
    );
  }
}
