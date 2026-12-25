import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/levels.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/level.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'habits_view_model.dart';

/// All habits, the levels, and the XP each kind of day can give.
class HabitsView extends ConsumerWidget {
  const HabitsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitsViewModelProvider);
    final bestMode = state.bestMode;

    return AppPage(
      title: 'Habit Tracker',
      subtitle: 'XP system · streaks · level progression',
      firstColumn: [
        _LevelCard(state),
        EqualRow(
          children: [
            StatBox(
              label: 'day streak',
              value: '${state.streak}🔥',
              color: AppColors.amberLight,
            ),
            StatBox(
              label: 'best mode',
              value: bestMode.label.split(' ').first,
              note: 'max ${maxXpFor(bestMode)} XP',
              color: AppColors.greenLight,
            ),
            StatBox(
              label: 'today',
              value: state.mode?.label.split(' ').first ?? '—',
            ),
          ],
        ),
        const _XpByModeCard(),
      ],
      secondColumn: [
        AppCard(
          label: 'Level progression',
          child: Column(
            spacing: 8,
            children: [
              for (final level in levels)
                _LevelRow(level: level, reached: state.totalXp >= level.minXp),
            ],
          ),
        ),
        for (final group in state.groups.entries)
          if (group.value.isNotEmpty)
            AppCard(
              label: group.key,
              child: Column(
                spacing: 8,
                children: [
                  for (final habit in group.value)
                    _HabitRow(
                      habit: habit,
                      done: state.isDone(habit),
                      countsToday: state.countsToday(habit),
                    ),
                ],
              ),
            ),
        const AstroNote(
          'Krittika sun: a sharp eye that can tip into perfectionism. Starting '
          'and dropping things is a habit, not fate, and streaks change it. '
          'One habit maintained for 30 days beats 10 habits maintained for 3 '
          'days.',
        ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard(this.state);

  final HabitsState state;

  @override
  Widget build(BuildContext context) {
    final level = state.level;
    final next = state.nextLevel;
    return AppCard(
      tint: AppColors.accent.withValues(alpha: 0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${level.emoji} ${level.badge}',
                      style: AppText.number.copyWith(fontSize: 22),
                    ),
                    Text(
                      'Level ${level.number} of ${levels.length}',
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${state.totalXp}',
                    style: AppText.number.copyWith(
                      fontSize: 30,
                      color: AppColors.accentLight,
                    ),
                  ),
                  const Text('total XP', style: AppText.small),
                ],
              ),
            ],
          ),
          if (next == null)
            Text(
              '${level.emoji} Maximum level reached. ${level.badge}.',
              style: AppText.small.copyWith(color: AppColors.accentLight),
            )
          else ...[
            XpBar(
              current: state.totalXp - level.minXp,
              max: next.minXp - level.minXp,
              color: AppColors.accent,
            ),
            Text(
              '${next.minXp - state.totalXp} XP to ${next.emoji} ${next.badge}',
              style: AppText.small,
            ),
          ],
        ],
      ),
    );
  }
}

class _XpByModeCard extends StatelessWidget {
  const _XpByModeCard();

  @override
  Widget build(BuildContext context) {
    final best = DayMode.values.map(maxXpFor).reduce((a, b) => a > b ? a : b);
    return AppCard(
      label: 'XP available by mode',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final mode in DayMode.values)
            Column(
              spacing: 4,
              children: [
                SpacedText(
                  '${mode.emoji} ${mode.label}',
                  '${maxXpFor(mode)} XP max',
                ),
                ProgressBar(
                  percent: percentOf(maxXpFor(mode), best),
                  color: Color(mode.accent),
                ),
              ],
            ),
          Text(
            'Weekly target: 400+ XP · 5 free days = '
            '${5 * maxXpFor(DayMode.free)} XP max',
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.level, required this.reached});

  final Level level;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final next = levelAfter(level);
    return Row(
      spacing: 12,
      children: [
        Text(level.emoji),
        Expanded(
          child: Text(
            'Lv ${level.number} · ${level.badge}',
            style: AppText.small.copyWith(
              fontWeight: FontWeight.w500,
              color: reached ? AppColors.text : null,
            ),
          ),
        ),
        Text(
          '${level.minXp}–${next == null ? '∞' : next.minXp - 1}',
          style: AppText.small,
        ),
        SizedBox(
          width: 14,
          child: reached
              ? const Icon(
                  Icons.check,
                  size: 14,
                  color: AppColors.greenLight,
                  semanticLabel: 'Reached',
                )
              : null,
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.done,
    required this.countsToday,
  });

  final Habit habit;
  final bool done;
  final bool countsToday;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: countsToday ? 1 : 0.65,
    child: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: done ? AppColors.greenBackground : AppColors.raised,
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Row(
        spacing: 12,
        children: [
          Text(habit.icon, style: const TextStyle(fontSize: 16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done ? '${habit.label} · done' : habit.label,
                  style: AppText.small.copyWith(
                    fontWeight: FontWeight.w500,
                    color: done ? AppColors.greenLight : AppColors.textSoft,
                  ),
                ),
                Text(habit.note, style: AppText.small),
              ],
            ),
          ),
          Pill('+${habit.xp}'),
        ],
      ),
    ),
  );
}
