import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'calendar_view_model.dart';
import 'day_details.dart';
import 'day_tile.dart';
import 'upcoming_list.dart';
import 'work_days_widget.dart';

/// A whole month, and next to it one list of everything that comes up. On a
/// phone the list is below the month.
class CalendarView extends ConsumerWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarViewModelProvider);
    final viewModel = ref.read(calendarViewModelProvider.notifier);
    final wide = AppPage.isWide(context);

    final month = _Month(
      state: state,
      onDay: (day) => _openDay(context, (viewModel) => viewModel.openDay(day)),
    );
    final upcoming = UpcomingList(
      today: state.today,
      items: state.upcoming,
      // A list next to the month scrolls by itself, so the month stays put.
      maxHeight: wide
          ? math.max(320, MediaQuery.sizeOf(context).height - 248)
          : null,
      onPlan: (item) => openPlan(context, item.plan!, item.date),
      onToggleDone: viewModel.toggleDone,
      onFixed: (date) => context.go(date.page),
    );

    final workDays = WorkDaysWidget(state.workYear);

    return AppPage(
      title: 'Calendar',
      subtitle: 'Your plans, exams, interviews and deadlines',
      fillsWidth: true,
      firstColumn: [
        MonthSwitch(
          text: monthName(state.month),
          onPrevious: viewModel.showPreviousMonth,
          onNext: viewModel.showNextMonth,
          trailing: Row(
            children: [
              if (!state.isThisMonth)
                TextButton(
                  onPressed: viewModel.showThisMonth,
                  child: const Text('Today'),
                ),
              IconButton.filled(
                onPressed: () => _openDay(
                  context,
                  (viewModel) => viewModel.openForm(state.today),
                ),
                tooltip: 'Add a plan',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Expanded(flex: 9, child: month),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [workDays, upcoming],
                ),
              ),
            ],
          )
        else ...[
          month,
          workDays,
          upcoming,
        ],
      ],
    );
  }
}

/// Shows [plan] on [day], ready to be changed.
void openPlan(BuildContext context, PlanEvent plan, String day) =>
    _openDay(context, (viewModel) => viewModel.openForm(day, plan));

/// Shows the day that [choose] opens, until it is closed.
Future<void> _openDay(
  BuildContext context,
  void Function(CalendarViewModel viewModel) choose,
) => openSheetOf(
  context,
  calendarViewModelProvider,
  (ref) {
    final state = ref.watch(calendarViewModelProvider);
    final day = state.openDay;
    return day == null
        ? null
        : SheetContent(
            title: longDate(day),
            child: DayDetails(
              state: state,
              viewModel: ref.read(calendarViewModelProvider.notifier),
              day: day,
            ),
          );
  },
  before: choose,
  after: (viewModel) => viewModel.closeDay(),
);

/// The days of the month, 7 in a row. On a wide screen the whole month fits
/// the height of the window.
class _Month extends StatelessWidget {
  const _Month({required this.state, required this.onDay});

  final CalendarState state;
  final ValueChanged<String> onDay;

  /// The room that the title, the month and the weekdays take.
  static const _above = 190.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = box.maxWidth < 600 ? 5.0 : 8.0;
      final width = (box.maxWidth - 6 * gap) / 7;
      final days = state.days;
      final weeks = days.length ~/ 7;
      final height = AppPage.isWide(context)
          ? ((MediaQuery.sizeOf(context).height - _above) / weeks - gap).clamp(
              72.0,
              150.0,
            )
          : math.max(width, MediaQuery.textScalerOf(context).scale(50));
      return Column(
        spacing: gap,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: gap,
              children: [
                for (final name in weekdayNames)
                  SizedBox(
                    width: width,
                    child: Text(
                      name,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: AppText.small.copyWith(color: AppColors.textSoft),
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < days.length; i += 7)
            Row(
              spacing: gap,
              children: [
                for (final day in days.skip(i).take(7))
                  SizedBox(
                    width: width,
                    height: height,
                    child: DayTile(
                      day: day,
                      isToday: day == state.today,
                      isInMonth: state.isInMonth(day),
                      work: state.workDay(day),
                      dates: state.fixedDatesOn(day),
                      plans: state.plansOn(day),
                      onTap: () => onDay(day),
                    ),
                  ),
              ],
            ),
        ],
      );
    },
  );
}
