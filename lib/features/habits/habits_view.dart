import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_header.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/levels.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/catalogue/habits.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/item_icons.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'habits_view_model.dart';

/// All habits, the levels, and the XP each kind of day can give.
class HabitsView extends ConsumerWidget {
  const HabitsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitsViewModelProvider);
    final mode = state.mode;
    return AppPage(
      title: 'Habits',
      subtitle: 'XP, streak and levels',
      children: [
        PageColumns([
          PageColumn([_LevelCard(state)]),
          PageColumn([
            StatsCard([
              Stat(
                'Streak',
                '${state.streak}',
                state.streak == 1 ? 'day' : 'days',
                onTap: () => openStreak(context),
              ),
              Stat(
                'Today',
                mode?.shortLabel ?? '–',
                mode == null
                    ? 'pick a kind of day on Today'
                    : '${state.xpToday} of ${maxXpFor(mode)} XP',
              ),
            ]),
          ], width: 1.618),
        ]),
        PageColumns([
          PageColumn([
            AppCard(
              title: 'All habits',
              end:
                  '${habits.where(state.isDone).length} of ${habits.length} '
                  'done today',
              child: RowList([
                for (final habit in habits)
                  ListRow(
                    habitName(habit.label),
                    endIcon: state.isDone(habit) ? Icons.check : null,
                    end: '+${habit.xp}',
                    onTap: () => openHabit(context, habit.id),
                  ),
              ]),
            ),
          ], width: 1.618),
          PageColumn([
            AppCard(
              title: 'Level progression',
              end: 'XP',
              child: RowList([
                for (final level in levels)
                  ListRow(
                    '${level.number}  ${level.badge}',
                    endIcon: state.totalXp >= level.minXp ? Icons.check : null,
                    end: switch (levelAfter(level)) {
                      final next? => '${level.minXp}–${next.minXp - 1}',
                      null => 'from ${level.minXp}',
                    },
                  ),
              ]),
            ),
            AppCard(
              title: 'XP by kind of day',
              child: RowList([
                for (final mode in DayMode.values)
                  ListRow(mode.shortLabel, end: '${maxXpFor(mode)} XP'),
              ]),
            ),
          ]),
        ]),
        StarCard(
          'One habit kept for 30 days beats ten habits kept for three.',
          onTap: () => openSheet(
            context,
            (_, _) => SheetContent(
              title: 'Star',
              child: Text(_stars, style: AppText.body),
            ),
          ),
        ),
      ],
    );
  }

  static const _stars =
      'One habit maintained for 30 days beats 10 habits maintained for 3 '
      'days.\n\nKrittika sun: a sharp eye that can tip into perfectionism. '
      'Starting and dropping things is a habit, not fate, and streaks change '
      'it.';
}

class _LevelCard extends StatelessWidget {
  const _LevelCard(this.state);

  final HabitsState state;

  @override
  Widget build(BuildContext context) {
    final level = state.level;
    final next = state.nextLevel;
    return AppCard(
      title: 'Level ${level.number} of ${levels.length}',
      end: '${state.totalXp} XP',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.s,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(level.badge, style: AppText.number),
          ),
          ProgressBar(
            percent: next == null
                ? 100
                : percentOf(
                    state.totalXp - level.minXp,
                    next.minXp - level.minXp,
                  ),
          ),
          Text(
            next == null
                ? 'Highest level reached'
                : '${next.minXp - state.totalXp} XP to ${next.badge}',
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}

/// Shows one habit with its note.
void openHabit(BuildContext context, String id) => openSheet(context, (_, ref) {
  final state = ref.watch(habitsViewModelProvider);
  final habit = habits.firstWhere((habit) => habit.id == id);
  return SheetContent(
    title: habitName(habit.label),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.m,
      children: [
        Text(habit.note, style: AppText.body),
        Text(
          [
            '+${habit.xp} XP',
            habit.isEveryDay
                ? 'every day'
                : 'on a day for '
                      '${habit.modes.map((mode) => mode.shortLabel).join(' or ')}',
            if (state.isDone(habit)) 'done today',
          ].join(', '),
          style: AppText.small,
        ),
      ],
    ),
  );
});
