import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/exam_rules.dart';
import '../../domain/rules/money_rules.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/sheet.dart';
import 'graph_widget.dart';
import 'habits_widget.dart';
import 'late_list.dart';
import 'main_task_widget.dart';
import 'mode_widget.dart';
import 'open_item.dart';
import 'today_view_model.dart';
import 'what_if_widget.dart';

/// Home: the kind of day, its to-dos, and everything else at a glance.
class TodayView extends ConsumerWidget {
  const TodayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayViewModelProvider);
    final viewModel = ref.read(todayViewModelProvider.notifier);

    return AppPage(
      title: state.greetingText,
      subtitle: state.dateText,
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          Spot.medium(
            MainTaskWidget(
              key: ValueKey(state.data.today), // a fresh field every day
              task: state.mainTask,
              done: state.mainTaskDone,
              onChanged: viewModel.setMainTask,
              onToggle: viewModel.toggleMainTask,
            ),
          ),
          Spot.medium(
            ModeWidget(
              selected: state.mode,
              workYear: state.workYear,
              isWorkDay: state.isWorkDay,
              onSelect: viewModel.chooseMode,
            ),
          ),
          Spot.large(
            HabitsWidget(state: state, onToggle: viewModel.toggleHabit),
          ),
          Spot.large(
            GraphWidget(
              graph: state.connections,
              onTap: () => _openGraph(context),
            ),
            topRight: true,
          ),
          if (state.hasLateTasks)
            Spot.medium(
              _LateWidget(state: state, onTap: () => _openLate(context)),
            ),
          Spot.medium(_UpcomingWidget(state)),
          Spot.small(_ExamWidget(state)),
          Spot.small(_StreakWidget(state)),
          const Spot.medium(WhatIfWidget()),
          Spot.small(_LevelWidget(state)),
          Spot.small(_MoneyWidget(state)),
          Spot.medium(
            HomeWidget(
              title: '✨ Stars',
              onTap: () => openSheet(
                context,
                (_, _) => SheetContent(
                  title: 'Stars',
                  child: Text(state.starsText, style: AppText.body),
                ),
              ),
              child: GlanceText(state.starsText),
            ),
          ),
        ]),
      ],
    );
  }

  /// The graph on the whole screen, where a tap opens an item.
  void _openGraph(BuildContext context) => showDialog(
    context: context,
    builder: (_) => Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(todayViewModelProvider);
        return LargeGraph(
          graph: state.connections,
          onOpen: (node) => openItem(context, state.data, node),
        );
      },
    ),
  );

  /// Everything late, with its buttons. Closes when nothing is left.
  void _openLate(BuildContext context) => openSheet(context, (sheet, ref) {
    final state = ref.watch(todayViewModelProvider);
    final viewModel = ref.read(todayViewModelProvider.notifier);
    if (!state.hasLateTasks) return null;
    return SheetContent(
      title: 'Late',
      child: LateList(
        projects: state.lateProjects,
        plans: state.missedPlans,
        today: state.data.today,
        onOpenProjects: () => context.go('/projects'),
        onPlanDone: viewModel.finishPlan,
        onPlanToToday: viewModel.movePlanToToday,
      ),
    );
  });
}

class _LateWidget extends StatelessWidget {
  const _LateWidget({required this.state, required this.onTap});

  final TodayState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final today = state.data.today;
    return HomeWidget(
      title: 'Late · ${state.lateProjects.length + state.missedPlans.length}',
      titleColor: AppColors.redLight,
      tint: AppColors.red.withValues(alpha: 0.16),
      onTap: onTap,
      child: FitRows(
        rows: [
          for (final project in state.lateProjects)
            GlanceRow(
              project.name,
              dot: AppColors.red,
              end: deadlineLabel(daysBetween(today, project.deadline)),
              endColor: AppColors.redLight,
            ),
          for (final plan in state.missedPlans)
            GlanceRow(
              plan.title,
              dot: AppColors.red,
              end: shortDate(plan.date),
              endColor: AppColors.redLight,
            ),
        ],
      ),
    );
  }
}

class _UpcomingWidget extends StatelessWidget {
  const _UpcomingWidget(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: 'Upcoming',
    onTap: () => context.go('/calendar'),
    child: state.upcoming.isEmpty
        ? const GlanceText('Nothing planned. Tap to open the calendar.')
        : FitRows(
            rows: [
              for (final item in state.upcoming)
                GlanceRow(
                  item.fixed?.title ??
                      '${item.plan!.time} ${item.plan!.title}'.trim(),
                  dot: Color(item.fixed?.color ?? 0xFF8ACBFF),
                  end: daysAheadText(daysBetween(state.data.today, item.date)),
                ),
            ],
          ),
  );
}

class _ExamWidget extends StatelessWidget {
  const _ExamWidget(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final exam = state.exam;
    void open() => context.go('/exams');
    if (exam == null) {
      return NumberWidget(
        title: 'Next exam',
        value: '–',
        caption: 'no date yet',
        onTap: open,
      );
    }
    final days = daysBetween(state.data.today, exam.date);
    final hours = hoursPerDayNeeded(exam, state.data.today);
    return NumberWidget(
      title: '🎓 ${exam.name}',
      value: days == 0 ? 'today' : '$days',
      caption: [
        if (days > 0) '${days == 1 ? 'day' : 'days'} to ${fullDate(exam.date)}',
        if (hours != null) '${hours}h a day',
      ].join(' · '),
      color: AppColors.amberLight,
      onTap: open,
    );
  }
}

class _StreakWidget extends StatelessWidget {
  const _StreakWidget(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) => NumberWidget(
    title: '🔥 Streak',
    value: '${state.streak}',
    caption:
        '🧊 ${state.freezeDays} freeze · 🎟️ ${state.skipPasses} skip\n'
        'next pass in ${state.daysToNextPass}d',
    onTap: () => openSheet(
      context,
      (_, _) => const SheetContent(
        title: 'Your streak',
        child: Text(streakHelp, style: AppText.body),
      ),
    ),
  );
}

/// Turns blue for a moment when a new level is reached.
class _LevelWidget extends StatelessWidget {
  const _LevelWidget(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final level = state.level;
    final next = state.nextLevel;
    final isNew = state.newLevel != null;
    return Semantics(
      liveRegion: isNew,
      child: NumberWidget(
        title: isNew ? '${level.emoji} Level up!' : '${level.emoji} Level',
        value: '${level.number}',
        caption: next == null
            ? '${level.badge} · ${state.totalXp} XP'
            : '${level.badge} · ${next.minXp - state.totalXp} XP to go',
        color: AppColors.accentLight,
        tint: isNew ? AppColors.accent.withValues(alpha: 0.3) : null,
        onTap: () => context.go('/habits'),
      ),
    );
  }
}

/// What others owe you, or else what you spent this month.
class _MoneyWidget extends StatelessWidget {
  const _MoneyWidget(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final owed = state.owedToYou;
    return NumberWidget(
      title: owed > 0 ? 'Owed to you' : 'Spent',
      value: euros(owed > 0 ? owed : state.spentThisMonth),
      caption: owed > 0 ? 'from group bills' : 'this month',
      onTap: () => context.go('/money'),
    );
  }
}
