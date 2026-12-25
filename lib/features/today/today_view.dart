import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/levels.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/level.dart';
import '../../domain/rules/streak_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'countdown_card.dart';
import 'habit_tile.dart';
import 'late_card.dart';
import 'main_task_card.dart';
import 'today_view_model.dart';
import 'what_if_card.dart';

/// Home: pick the kind of day and tick off its habits.
class TodayView extends ConsumerWidget {
  const TodayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayViewModelProvider);
    final viewModel = ref.read(todayViewModelProvider.notifier);
    final mode = state.mode;
    final newLevel = state.newLevel;
    final exam = state.exam;
    final wide = AppPage.isWide(context);

    return AppPage(
      firstColumn: [
        if (newLevel != null) _LevelUpCard(newLevel),
        MainTaskCard(
          key: ValueKey(state.data.today), // a fresh field every day
          task: state.mainTask,
          done: state.mainTaskDone,
          onChanged: viewModel.setMainTask,
          onToggle: viewModel.toggleMainTask,
        ),
        _HeaderCard(state),
        if (exam != null)
          CountdownCard(
            exam: exam,
            today: state.data.today,
            onTap: () => context.go('/exams'),
          ),
        AstroNote(state.moonText),
        _ModeCard(selected: mode, onSelect: viewModel.chooseMode),
        if (state.hasLateTasks)
          LateCard(
            projects: state.lateProjects,
            plans: state.missedPlans,
            today: state.data.today,
            onOpenProjects: () => context.go('/projects'),
            onPlanDone: viewModel.finishPlan,
            onPlanToToday: viewModel.movePlanToToday,
          ),
        if (wide) const WhatIfCard(),
      ],
      secondColumn: [
        if (mode == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Text(
              "👆 Pick your mode to load today's tasks",
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.textFaint),
            ),
          )
        else ...[
          _HabitsCard(
            state: state,
            mode: mode,
            onToggle: (habit) => viewModel.toggleHabit(habit),
          ),
          EqualRow(
            children: [
              StatBox(
                label: 'earned today',
                value: '${state.xpToday}',
                color: Color(mode.accentLight),
              ),
              StatBox(
                label: 'remaining',
                value: '${state.maxXp - state.xpToday}',
              ),
            ],
          ),
          AstroNote(mode.note),
        ],
        // On a phone the habits come first.
        if (!wide) const WhatIfCard(),
      ],
    );
  }
}

class _LevelUpCard extends StatelessWidget {
  const _LevelUpCard(this.level);

  final Level level;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: AppCard(
      lineColor: AppColors.accent.withValues(alpha: 0.4),
      child: Row(
        spacing: 12,
        children: [
          Text(level.emoji, style: const TextStyle(fontSize: 24)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${level.number} — ${level.badge}',
                  style: AppText.strong,
                ),
                const Text('Saturn noticed. Keep going.', style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Date, greeting, streak, freeze days, skip passes and the way to the top level.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final level = state.level;
    final freezeDays = state.freezeDays;
    final passes = state.skipPasses;
    final toPass = state.daysToNextPass;
    // The last step of the old bar was 1500, one XP before the top level.
    final goalXp = levels.last.minXp - 1;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(state.dateText, style: AppText.small),
                    Text(
                      state.greetingText,
                      style: AppText.title.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 4,
                  children: [
                    Text(
                      '🔥 ${state.streak} day streak',
                      style: AppText.small,
                      textAlign: TextAlign.end,
                    ),
                    Tooltip(
                      message:
                          'A freeze day covers a missed day by itself. You '
                          'get $freezeDaysPerMonth every month.',
                      child: Text(
                        '🧊 $freezeDays freeze '
                        '${freezeDays == 1 ? 'day' : 'days'}',
                        style: AppText.small,
                        textAlign: TextAlign.end,
                      ),
                    ),
                    Tooltip(
                      message:
                          'Every $daysPerSkipPass active days earn a skip '
                          'pass. It covers a missed day when the freeze days '
                          'are used up. Without either, a missed day only '
                          'takes $lostPerMissedDay off your streak.',
                      child: Text(
                        '🎟️ $passes skip ${passes == 1 ? 'pass' : 'passes'}\n'
                        'next pass in ${toPass}d',
                        style: AppText.small,
                        textAlign: TextAlign.end,
                      ),
                    ),
                    Pill(
                      '${level.emoji} Lv ${level.number} · ${level.badge}',
                      color: AppColors.textSoft,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${state.totalXp}',
                    style: AppText.number.copyWith(fontSize: 40),
                    children: [
                      TextSpan(
                        text: ' XP\nof $goalXp to ${levels.last.badge}',
                        style: AppText.small,
                      ),
                    ],
                  ),
                ),
              ),
              ArcGauge(
                percent: percentOf(state.totalXp, goalXp),
                caption: 'to the top',
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final step in levels)
                  Opacity(
                    opacity: state.totalXp >= step.minXp ? 1 : 0.35,
                    child: Text(step.emoji, style: AppText.small),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three kinds of day.
class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.selected, required this.onSelect});

  final DayMode? selected;
  final ValueChanged<DayMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = this.selected;
    return AppCard(
      label: "What's today?",
      child: Column(
        spacing: 12,
        children: [
          EqualRow(
            children: [
              for (final mode in DayMode.values)
                _ModeButton(
                  mode: mode,
                  selected: mode == selected,
                  onTap: () => onSelect(mode),
                ),
            ],
          ),
          if (selected != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Color(selected.accentBackground),
                borderRadius: BorderRadius.circular(AppRadius.box),
              ),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      selected.tagline,
                      style: AppText.small.copyWith(
                        color: Color(selected.accentLight),
                      ),
                    ),
                  ),
                  Text('max ${maxXpFor(selected)} XP', style: AppText.small),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final DayMode mode;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (mode) {
    DayMode.work => Icons.work_outline,
    DayMode.free => Icons.wb_sunny_outlined,
    DayMode.exam => Icons.school_outlined,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? Color(mode.accentBackground) : AppColors.raised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.box),
        side: BorderSide(
          color: selected ? Color(mode.accent) : AppColors.raisedLine,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            spacing: 8,
            children: [
              Icon(
                _icon,
                size: 22,
                color: selected ? Color(mode.accentLight) : AppColors.textMuted,
              ),
              Text(
                mode.label,
                textAlign: TextAlign.center,
                style: AppText.small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: selected ? Color(mode.accentLight) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The list to tick off, and today's XP.
class _HabitsCard extends StatelessWidget {
  const _HabitsCard({
    required this.state,
    required this.mode,
    required this.onToggle,
  });

  final TodayState state;
  final DayMode mode;
  final HabitCallback onToggle;

  @override
  Widget build(BuildContext context) => AppCard(
    label: "Today's habits · ${state.doneCount}/${state.habits.length} done",
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        SegmentBar(
          filled: state.doneCount,
          total: state.habits.length,
          color: Color(mode.accent),
        ),
        if (state.allDone) const _AllDoneNote(),
        for (final habit in state.habits)
          HabitTile(
            habit: habit,
            mode: mode,
            done: state.isDone(habit),
            onTap: () => onToggle(habit),
          ),
        const SizedBox(height: 4),
        XpBar(
          current: state.xpToday,
          max: state.maxXp,
          color: Color(mode.accent),
        ),
      ],
    ),
  );
}

class _AllDoneNote extends StatelessWidget {
  const _AllDoneNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.greenBackground,
      borderRadius: BorderRadius.circular(AppRadius.box),
      border: Border.all(color: AppColors.green.withValues(alpha: 0.67)),
    ),
    child: Row(
      spacing: 12,
      children: [
        const Text('✅', style: TextStyle(fontSize: 18)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'All done for today',
                style: AppText.body.copyWith(color: AppColors.greenLight),
              ),
              const Text(
                'Saturn noticed. Rahu approves.',
                style: AppText.small,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
