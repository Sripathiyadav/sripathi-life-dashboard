import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/work_day_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import '../journal/journal_field.dart';
import '../settings/sync_widget.dart';
import 'graph_widget.dart';
import 'late_list.dart';
import 'open_item.dart';
import 'tick_row.dart';
import 'today_view_model.dart';
import 'todo_card.dart';
import 'what_if_tree.dart';
import 'what_if_view_model.dart';

/// Home: the kind of day, its to-dos, and everything else at a glance.
class TodayView extends ConsumerWidget {
  const TodayView({super.key});

  /// The two rows of a wide screen: the lower one is 1.618 times as high.
  static const _upperHeight = 254.0;
  static const _lowerHeight = 411.0;

  /// A narrow column compared to a wide one.
  static const _narrow = 0.618;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayViewModelProvider);
    final viewModel = ref.read(todayViewModelProvider.notifier);

    final sync = [
      if (ref.watch(syncControllerProvider).needsUser) const SyncCard(),
    ];
    final modes = _ModeCard(state: state, onSelect: viewModel.chooseMode);
    final todos = TodoCard(state: state, viewModel: viewModel);
    final extras = ExtraCard(state: state, viewModel: viewModel);
    final graph = GraphCard(
      graph: state.connections,
      onTap: () => _openGraph(context),
    );
    final money = _MoneyCard(state);
    final journal = TodayJournal(
      key: ValueKey(state.data.today), // a fresh field every day
      text: state.journal,
      onChanged: viewModel.writeJournal,
    );
    final star = StarCard(
      state.moonText,
      onTap: () => openSheet(
        context,
        (_, _) => SheetContent(
          title: 'Star',
          child: Text(state.starsText, style: AppText.body),
        ),
      ),
    );

    if (!AppPage.isWide(context)) {
      return AppPage(
        children: [
          const SizedBox(), // the gap below the header
          ...sync,
          modes,
          todos,
          extras,
          AppCard(
            title: 'Upcoming',
            child: _Upcoming(state, onOpenLate: () => _openLate(context)),
          ),
          SizedBox(height: 233, child: graph),
          money,
          const AppSurface(child: _WhatIf()),
          journal,
          star,
        ],
      );
    }

    // Larger text needs more room.
    final scale = math.max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
    return AppPage(
      children: [
        ...sync,
        SizedBox(
          height: _upperHeight * scale,
          child: PageColumns([
            PageColumn([money], width: _narrow),
            PageColumn([modes]),
            PageColumn([graph]),
          ]),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _lowerHeight),
          child: PageColumns([
            PageColumn([todos]),
            PageColumn([extras]),
            PageColumn([
              AppSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpace.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpace.m,
                        children: [
                          const CardHeading('Upcoming'),
                          _Upcoming(
                            state,
                            onOpenLate: () => _openLate(context),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, thickness: 1, color: AppColors.line),
                    const Expanded(child: _WhatIf()),
                  ],
                ),
              ),
            ], width: _narrow),
          ]),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.l,
          children: [
            Expanded(flex: 1000, child: journal),
            Expanded(flex: 1618, child: star),
          ],
        ),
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

/// The three kinds of day, each with the number that goes with it.
class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.state, required this.onSelect});

  final TodayState state;
  final ValueChanged<DayMode> onSelect;

  (String, String) _numberOf(DayMode mode, {required bool isWide}) {
    switch (mode) {
      case DayMode.work:
        return (
          workDaysText(state.workYear.used),
          // The day started in Work by itself.
          state.mode == DayMode.work && !state.isWorkDay
              ? 'tap to count today'
              : isWide
              ? 'of $workDaysPerYear days used'
              : 'of $workDaysPerYear days',
        );
      case DayMode.free:
        return (
          '${state.todoCountOf(DayMode.free)}',
          isWide ? 'to-dos today' : 'to-dos',
        );
      case DayMode.exam:
        final exam = state.exam;
        if (exam == null) return ('–', isWide ? 'no exam date yet' : 'no date');
        final days = daysBetween(state.data.today, exam.date);
        final unit = days == 1 ? 'day' : 'days';
        return (
          '$days',
          days == 0
              ? 'exam today'
              : isWide
              ? '$unit to next exam'
              : '$unit left',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppPage.isWide(context);
    return AppSurface(
      child: Segments([
        for (final mode in DayMode.values)
          () {
            final isSelected = mode == state.mode;
            final (number, caption) = _numberOf(mode, isWide: isWide);
            return Segment(
              isSelected: isSelected,
              onTap: () => onSelect(mode),
              child: NumberBlock(
                title: mode.shortLabel,
                titleColor: isSelected ? AppColors.accent : null,
                titleIcon: isSelected ? Icons.check : null,
                value: number,
                caption: caption,
              ),
            );
          }(),
      ]),
    );
  }
}

/// What was spent this month, and what is left.
class _MoneyCard extends StatelessWidget {
  const _MoneyCard(this.state);

  final TodayState state;

  @override
  Widget build(BuildContext context) {
    final month = state.month;
    final spent = NumberBlock(value: euros(month.spending), caption: 'spent');
    final left = NumberBlock(value: euros(month.left), caption: 'left');
    return AppSurface(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: () => context.go('/money'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: AppSpace.m,
                children: [
                  const CardHeading('Money', end: 'this month'),
                  if (AppPage.isWide(context))
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpace.m,
                      children: [
                        spent,
                        Divider(height: 1, thickness: 1, color: AppColors.line),
                        left,
                      ],
                    )
                  else
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(child: spent),
                          VerticalDivider(
                            width: 2 * AppSpace.l,
                            thickness: 1,
                            color: AppColors.line,
                          ),
                          Expanded(child: left),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What is late, in red, and then what comes next.
class _Upcoming extends StatelessWidget {
  const _Upcoming(this.state, {required this.onOpenLate});

  final TodayState state;
  final VoidCallback onOpenLate;

  static const _most = 3;

  @override
  Widget build(BuildContext context) {
    final today = state.data.today;
    final late = [
      for (final project in state.lateProjects)
        (project.name, deadlineLabel(daysBetween(today, project.deadline))),
      for (final plan in state.missedPlans)
        (plan.title, 'missed ${shortDate(plan.date)}'),
    ];
    return RowList(empty: 'Nothing planned.', [
      for (final (title, since) in late.take(_most))
        ListRow(title, end: since, endColor: AppColors.red, onTap: onOpenLate),
      if (late.length > _most)
        ListRow(
          '${late.length - _most} more late',
          endIcon: Icons.chevron_right,
          onTap: onOpenLate,
        ),
      for (final item in state.upcoming.take(_most))
        ListRow(
          item.title,
          end: daysAheadText(daysBetween(today, item.date)),
          onTap: () => context.go('/calendar'),
        ),
    ]);
  }
}

/// The latest open questions. A tap opens the whole tree.
class _WhatIf extends ConsumerWidget {
  const _WhatIf();

  static const _most = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(whatIfViewModelProvider);
    final viewModel = ref.read(whatIfViewModelProvider.notifier);
    final open = [
      for (final question in state.questions.reversed)
        if (!question.settled) question,
    ];
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.m,
            children: [
              CardHeading(
                'What if',
                trailing: state.questions.isEmpty
                    ? null
                    : HeadingLink(
                        '${open.length} open',
                        onTap: () => openWhatIfs(context),
                      ),
              ),
              RowsBesidePlus([
                if (open.isEmpty) ...[
                  const EmptyText('Park a worry here and go on.'),
                  const SizedBox(height: AppSpace.m),
                ],
                for (final question in open.take(_most))
                  ListRow(question.text, onTap: () => openWhatIfs(context)),
              ]),
            ],
          ),
        ),
        Positioned(
          right: AppSpace.l,
          bottom: AppSpace.l,
          child: PlusButton(
            label: 'Add a what if',
            onTap: () => openAddSheet(
              context,
              title: 'Add a what if',
              hint: 'What if...',
              note: 'Parked here, so you can go back to work.',
              onAdd: viewModel.add,
            ),
          ),
        ),
      ],
    );
  }
}
