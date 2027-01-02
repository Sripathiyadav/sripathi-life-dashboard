import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'calendar_view_model.dart';
import 'day_details.dart';
import 'day_tile.dart';
import 'upcoming_list.dart';
import 'work_days_card.dart';

/// A whole month, and next to it the work days and what comes up. On a phone
/// they are below the month.
class CalendarView extends ConsumerWidget {
  const CalendarView({super.key});

  /// How many of the next dates the page names.
  static const _most = 9;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarViewModelProvider);
    final viewModel = ref.read(calendarViewModelProvider.notifier);
    final upcoming = state.upcoming;

    return AppPage(
      title: 'Calendar',
      subtitle: 'Plans, exams, interviews and deadlines',
      action: StepSwitch(
        text: monthName(state.month),
        unit: 'month',
        onPrevious: viewModel.showPreviousMonth,
        onNext: viewModel.showNextMonth,
        onNow: state.isThisMonth ? null : viewModel.showThisMonth,
      ),
      children: [
        PageColumns([
          PageColumn([
            _Month(
              state: state,
              onDay: (day) =>
                  _openDay(context, (viewModel) => viewModel.openDay(day)),
            ),
          ], width: 1.618),
          PageColumn([
            WorkDaysCard(state.workYear),
            AppCard(
              title: 'Upcoming',
              trailing: upcoming.length <= _most
                  ? null
                  : HeadingLink(
                      'All ${upcoming.length}',
                      onTap: () => _openUpcoming(context),
                    ),
              onAdd: () => _openDay(
                context,
                (viewModel) => viewModel.openForm(state.today),
              ),
              addLabel: 'Add a plan',
              child: RowList(
                empty:
                    'Nothing yet. Exams, deadlines and interviews show up '
                    'here by themselves.',
                [
                  for (final item in upcoming.take(_most))
                    ListRow(
                      item.time.isEmpty
                          ? item.title
                          : '${item.title}, ${item.time}',
                      end: daysAheadText(daysBetween(state.today, item.date)),
                      endColor: item.fixed == null ? null : AppColors.accent,
                      onTap: () => _openItem(context, item),
                    ),
                ],
              ),
            ),
          ]),
        ]),
      ],
    );
  }

  void _openItem(BuildContext context, UpcomingItem item) => switch (item) {
    UpcomingItem(:final fixed?) => context.go(fixed.page),
    UpcomingItem(:final plan?) => openPlan(context, plan, item.date),
    _ => _openDay(context, (viewModel) => viewModel.openDay(item.date)),
  };

  void _openUpcoming(BuildContext context) => openSheet(context, (sheet, ref) {
    final state = ref.watch(calendarViewModelProvider);
    return SheetContent(
      title: 'Upcoming',
      child: UpcomingList(
        today: state.today,
        items: state.upcoming,
        onTap: (item) {
          Navigator.pop(sheet);
          _openItem(context, item);
        },
        onToggleDone: ref.read(calendarViewModelProvider.notifier).toggleDone,
      ),
    );
  });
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

/// The days of the month, 7 in a row, with a line between the weeks.
class _Month extends StatelessWidget {
  const _Month({required this.state, required this.onDay});

  final CalendarState state;
  final ValueChanged<String> onDay;

  @override
  Widget build(BuildContext context) {
    final isWide = AppPage.isWide(context);
    final days = state.days;
    final height = MediaQuery.textScalerOf(context).scale(isWide ? 110 : 55);
    final weeks = [
      for (var i = 0; i < days.length; i += 7)
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in days.skip(i).take(7))
                    Expanded(
                      child: DayTile(
                        day: day,
                        hasText: isWide,
                        isToday: day == state.today,
                        isInMonth: state.isInMonth(day),
                        work: state.workDay(day),
                        dates: state.fixedDatesOn(day),
                        plans: state.plansOn(day),
                        phoneEvents: state.phoneEventsOn(day),
                        onTap: () => onDay(day),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    ];
    return AppSurface(
      child: Padding(
        padding: EdgeInsets.all(isWide ? AppSpace.l : AppSpace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.m),
                child: Row(
                  children: [
                    for (final name in weekdayNames)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: isWide ? 13 : 0),
                          child: Text(
                            name,
                            maxLines: 1,
                            softWrap: false,
                            textAlign: isWide
                                ? TextAlign.start
                                : TextAlign.center,
                            style: AppText.small,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ...weeks,
          ],
        ),
      ),
    );
  }
}
