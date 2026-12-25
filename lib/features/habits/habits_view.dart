import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/levels.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/catalogue/habits.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/level.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'habits_view_model.dart';

/// All habits, the levels, and the XP each kind of day can give.
class HabitsView extends ConsumerWidget {
  const HabitsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitsViewModelProvider);
    final bestMode = state.bestMode;

    final mode = state.mode;
    return AppPage(
      title: 'Habit Tracker',
      subtitle: 'XP system · streaks · level progression',
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          Spot.medium(_LevelWidget(state)),
          Spot.small(
            NumberWidget(
              title: '🔥 Streak',
              value: '${state.streak}',
              caption: state.streak == 1 ? 'day' : 'days',
              color: AppColors.amberLight,
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Today',
              value: mode?.label.split(' ').first ?? '—',
              caption:
                  'best: ${bestMode.label.split(' ').first}, '
                  'max ${maxXpFor(bestMode)} XP',
            ),
          ),
          for (final group in state.groups.entries)
            if (group.value.isNotEmpty)
              // Up to three habits fit a medium one.
              (group.value.length > 3 ? Spot.large : Spot.medium)(
                _GroupWidget(
                  name: group.key,
                  habits: group.value,
                  state: state,
                ),
              ),
          Spot.medium(
            HomeWidget(
              title: 'XP by mode',
              child: FitRows(
                rows: [
                  for (final mode in DayMode.values)
                    GlanceRow(
                      mode.label,
                      dot: Color(mode.accent),
                      end: '${maxXpFor(mode)} XP',
                    ),
                ],
              ),
            ),
          ),
          Spot.large(
            HomeWidget(
              title: 'Level progression',
              child: FitRows(
                rows: [
                  for (final level in levels)
                    _LevelRow(
                      level: level,
                      reached: state.totalXp >= level.minXp,
                    ),
                ],
              ),
            ),
          ),
          Spot.medium(
            HomeWidget(
              title: '✨ Stars',
              onTap: () => openSheet(
                context,
                (_, _) => const SheetContent(
                  title: 'Stars',
                  child: Text(_stars, style: AppText.body),
                ),
              ),
              child: const GlanceText(_stars),
            ),
          ),
        ]),
      ],
    );
  }

  static const _stars =
      'One habit maintained for 30 days beats 10 habits maintained for 3 '
      'days.\n\nKrittika sun: a sharp eye that can tip into perfectionism. '
      'Starting and dropping things is a habit, not fate, and streaks change '
      'it.';
}

class _LevelWidget extends StatelessWidget {
  const _LevelWidget(this.state);

  final HabitsState state;

  @override
  Widget build(BuildContext context) {
    final level = state.level;
    final next = state.nextLevel;
    return HomeWidget(
      title: 'Level ${level.number} of ${levels.length}',
      tint: AppColors.accent.withValues(alpha: 0.14),
      trailing: Text(
        '${state.totalXp} XP',
        style: AppText.small.copyWith(color: AppColors.accentLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${level.emoji} ${level.badge}',
                style: AppText.number,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              ProgressBar(
                percent: next == null
                    ? 100
                    : percentOf(
                        state.totalXp - level.minXp,
                        next.minXp - level.minXp,
                      ),
                color: AppColors.accent,
              ),
              Text(
                next == null
                    ? 'Maximum level reached.'
                    : '${next.minXp - state.totalXp} XP to ${next.emoji} '
                          '${next.badge}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One group of habits. A tap shows them with their notes.
class _GroupWidget extends StatelessWidget {
  const _GroupWidget({
    required this.name,
    required this.habits,
    required this.state,
  });

  final String name;
  final List<Habit> habits;
  final HabitsState state;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: name,
    onTap: () => openSheet(
      context,
      (_, _) => SheetContent(
        title: name,
        child: Column(
          spacing: 8,
          children: [
            for (final habit in habits)
              _HabitRow(
                habit: habit,
                done: state.isDone(habit),
                countsToday: state.countsToday(habit),
              ),
          ],
        ),
      ),
    ),
    child: FitRows(
      rows: [
        for (final habit in habits)
          GlanceRow(
            '${habit.icon}  ${habit.label}',
            done: state.isDone(habit),
            end: '+${habit.xp}',
          ),
      ],
    ),
  );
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

/// Shows one habit with its note.
void openHabit(BuildContext context, String id) => openSheet(context, (_, ref) {
  final state = ref.watch(habitsViewModelProvider);
  final habit = habits.firstWhere((habit) => habit.id == id);
  return SheetContent(
    title: habit.label,
    child: _HabitRow(
      habit: habit,
      done: state.isDone(habit),
      countsToday: state.countsToday(habit),
    ),
  );
});
