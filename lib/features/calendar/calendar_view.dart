import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import 'calendar_view_model.dart';
import 'day_tile.dart';
import 'plan_form.dart';

/// One week as a calendar: a tile for each day, with your plans, the exams and
/// the deadlines.
class CalendarView extends ConsumerWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarViewModelProvider);
    final viewModel = ref.read(calendarViewModelProvider.notifier);

    return AppPage(
      title: 'Week',
      subtitle: 'Your plans, exams and deadlines',
      fillsWidth: true,
      firstColumn: [
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: viewModel.showPreviousWeek,
              tooltip: 'Previous week',
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: TextButton(
                onPressed: viewModel.showThisWeek,
                child: Text.rich(
                  TextSpan(
                    text: state.weekText,
                    style: AppText.body.copyWith(color: AppColors.textSoft),
                    children: [
                      if (!state.isThisWeek)
                        TextSpan(
                          text: '  back to today',
                          style: AppText.small.copyWith(
                            color: AppColors.accentLight,
                          ),
                        ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed: viewModel.showNextWeek,
              tooltip: 'Next week',
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        _DayGrid(state: state, viewModel: viewModel),
      ],
    );
  }
}

/// The seven tiles. They grow with the screen, and wrap when they would get too
/// small. The details of the open day sit right below its row.
class _DayGrid extends StatelessWidget {
  const _DayGrid({required this.state, required this.viewModel});

  final CalendarState state;
  final CalendarViewModel viewModel;

  static const _gap = 12.0;

  /// With 7, 4 or 3 tiles in a row, none gets smaller than this. Below that,
  /// there are always 2.
  static const _minSide = 150.0;

  static double _side(double width, int columns) =>
      (width - _gap * (columns - 1)) / columns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final columns = [7, 4, 3].firstWhere(
        (columns) => _side(width, columns) >= _minSide,
        orElse: () => 2,
      );
      final days = state.days;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          for (var i = 0; i < days.length; i += columns) ...[
            Row(
              spacing: _gap,
              children: [
                for (final day in days.skip(i).take(columns))
                  DayTile(
                    day: day,
                    today: state.today,
                    side: _side(width, columns),
                    isOpen: state.openDay == day,
                    dates: state.fixedDatesOn(day),
                    plans: state.plansOn(day),
                    onTap: () => viewModel.toggleDay(day),
                    onAdd: () => viewModel.openForm(day),
                  ),
              ],
            ),
            for (final day in days.skip(i).take(columns))
              if (state.openDay == day)
                _ScrollHere(
                  key: ValueKey(day),
                  child: _DayDetails(
                    state: state,
                    viewModel: viewModel,
                    day: day,
                  ),
                ),
          ],
        ],
      );
    },
  );
}

/// Scrolls to [child] when it appears. On a phone the bar at the bottom would
/// cover it otherwise.
class _ScrollHere extends StatefulWidget {
  const _ScrollHere({super.key, required this.child});

  final Widget child;

  @override
  State<_ScrollHere> createState() => _ScrollHereState();
}

class _ScrollHereState extends State<_ScrollHere> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || AppPage.isWide(context)) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.4,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Everything on one day, to tick off, change and add to.
class _DayDetails extends StatelessWidget {
  const _DayDetails({
    required this.state,
    required this.viewModel,
    required this.day,
  });

  final CalendarState state;
  final CalendarViewModel viewModel;
  final String day;

  @override
  Widget build(BuildContext context) {
    final dates = state.fixedDatesOn(day);
    final plans = state.plansOn(day);
    final editing = state.editing;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(child: Text(longDate(day), style: AppText.strong)),
              IconButton(
                onPressed: () => viewModel.toggleDay(day),
                tooltip: 'Close',
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (dates.isEmpty && plans.isEmpty && state.formDay != day)
            const Text('Nothing planned.', style: AppText.small),
          for (final date in dates) _FixedDateRow(date),
          for (final plan in plans)
            _PlanRow(
              plan: plan,
              onTap: () => viewModel.openForm(day, plan),
              onToggleDone: () => viewModel.toggleDone(plan),
            ),
          if (state.formDay == day)
            PlanForm(
              // A new key gives every plan its own fresh form.
              key: ValueKey(editing?.id ?? day),
              plan: editing,
              day: day,
              onSave: viewModel.savePlan,
              onCancel: viewModel.closeForm,
              onDelete: editing == null ? null : viewModel.deletePlan,
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => viewModel.openForm(day),
                child: const Text('+ Add a plan'),
              ),
            ),
        ],
      ),
    );
  }
}

class _FixedDateRow extends StatelessWidget {
  const _FixedDateRow(this.date);

  final FixedDate date;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Color(date.color).withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(AppRadius.box),
    ),
    child: Text(
      date.title,
      style: AppText.small.copyWith(
        color: Color(date.color),
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.plan,
    required this.onTap,
    required this.onToggleDone,
  });

  final PlanEvent plan;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.accent.withValues(alpha: 0.11),
    borderRadius: BorderRadius.circular(AppRadius.box),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          spacing: 8,
          children: [
            if (plan.time.isNotEmpty)
              Text(
                plan.time,
                style: AppText.small.copyWith(color: AppColors.accentLight),
              ),
            Expanded(
              child: Text(
                plan.title,
                style: AppText.small.copyWith(
                  color: plan.done ? null : AppColors.textSoft,
                  decoration: plan.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (plan.repeat.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(13),
                child: Icon(
                  Icons.repeat,
                  size: 14,
                  color: AppColors.textMuted,
                  semanticLabel: 'Repeats weekly',
                ),
              )
            else
              IconButton(
                onPressed: onToggleDone,
                tooltip: plan.done
                    ? 'Open ${plan.title} again'
                    : 'Mark ${plan.title} as done',
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  plan.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: plan.done ? AppColors.greenLight : AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
