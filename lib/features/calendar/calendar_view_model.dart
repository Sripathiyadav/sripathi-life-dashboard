import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/phone_event.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/models/work_day.dart';
import '../../domain/rules/calendar_rules.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/phone_calendar_rules.dart' as phone;
import '../../domain/rules/work_day_rules.dart';
import '../../domain/rules/work_day_rules.dart' as rules;

/// Everything the Calendar page shows.
class CalendarState {
  const CalendarState({
    required this.data,
    required this.month,
    this.openDay,
    this.formDay,
    this.editing,
  });

  final AppData data;

  /// The month on screen, as `YYYY-MM`.
  final String month;

  /// The day whose details are open, or null.
  final String? openDay;

  /// The day whose form is open, or null.
  final String? formDay;

  /// The plan in the form, or null for a new one.
  final PlanEvent? editing;

  String get today => data.today;
  List<String> get days => monthGrid(month);
  bool get isThisMonth => month == monthOf(today);
  bool isInMonth(String day) => monthOf(day) == month;

  /// Everything from today on, whatever month is on screen.
  List<UpcomingItem> get upcoming => upcomingOf(data);

  WorkDay? workDay(String day) => workDayOn(data, day);

  /// Days to come can't be work days yet.
  bool canWork(String day) => day.compareTo(today) <= 0;

  /// The year of the month on screen.
  WorkYear get workYear => WorkYear(workYearOf(month), data.workDays);

  List<PlanEvent> plansOn(String day) => eventsOn(data.events, day);
  List<PhoneEvent> phoneEventsOn(String day) =>
      phone.phoneEventsOn(data.phoneEvents, day);
  List<FixedDate> fixedDatesOn(String day) => [
    for (final d in fixedDatesOf(data))
      if (d.date == day) d,
  ];
}

final calendarViewModelProvider =
    NotifierProvider.autoDispose<CalendarViewModel, CalendarState>(
      CalendarViewModel.new,
    );

class CalendarViewModel extends PageViewModel<CalendarState> {
  String? _month;
  String? _openDay;
  String? _formDay;
  PlanEvent? _editing;

  @override
  CalendarState stateFor(AppData data) => CalendarState(
    data: data,
    month: _month ?? monthOf(data.today),
    openDay: _openDay,
    formDay: _formDay,
    editing: _editing,
  );

  void showPreviousMonth() => _show(addMonths(state.month, -1));
  void showNextMonth() => _show(addMonths(state.month, 1));
  void showThisMonth() => _show(null);

  void _show(String? month) {
    _month = month;
    refresh();
  }

  void openDay(String day) {
    _openDay = day;
    closeForm();
  }

  void closeDay() {
    _openDay = null;
    closeForm();
  }

  /// Opens the form in the details of [day], for a new plan or for [event].
  void openForm(String day, [PlanEvent? event]) {
    _openDay = day;
    _formDay = day;
    _editing = event;
    refresh();
  }

  void closeForm() {
    _formDay = null;
    _editing = null;
    refresh();
  }

  /// Saves the form and shows the day of the plan.
  void savePlan({
    required String title,
    required String date,
    required String time,
    required Set<int> repeat,
  }) {
    if (title.trim().isEmpty || date.isEmpty) return;
    final old = _editing;
    final plan = PlanEvent(
      id: old?.id ?? newId(ref),
      title: title.trim(),
      date: date,
      time: time,
      repeat: repeat,
      // A plan moved to another day is open again.
      done: old != null && old.done && old.date == date && repeat.isEmpty,
    );
    _update(
      (events) => old == null
          ? [...events, plan]
          : [for (final e in events) e.id == old.id ? plan : e],
    );
    _month = monthOf(date);
    _openDay = date;
    closeForm();
  }

  void markWorkDay(String day, {required bool isHalf}) =>
      update((data) => rules.markWorkDay(data, day, isHalf: isHalf));

  void removeWorkDay(String day) =>
      update((data) => rules.removeWorkDay(data, day));

  /// Ticks a plan off, or opens it again.
  void toggleDone(PlanEvent plan) => _update(
    (events) => [
      for (final e in events) e.id == plan.id ? e.copyWith(done: !e.done) : e,
    ],
  );

  void deletePlan() {
    final old = _editing;
    if (old == null) return;
    _update(
      (events) => [
        for (final e in events)
          if (e.id != old.id) e,
      ],
    );
    closeForm();
  }

  void _update(List<PlanEvent> Function(List<PlanEvent> events) change) =>
      update((data) => data.copyWith(events: change(data.events)));
}
