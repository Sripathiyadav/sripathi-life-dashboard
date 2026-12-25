import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/calendar_rules.dart';
import '../../domain/rules/dates.dart';

/// Everything the Week page shows.
class CalendarState {
  const CalendarState({
    required this.data,
    required this.shownDay,
    this.openDay,
    this.formDay,
    this.editing,
  });

  final AppData data;

  /// The page shows the week around this day.
  final String shownDay;

  /// The day whose details are shown below its tile, or null.
  final String? openDay;

  /// The day whose form is open, or null.
  final String? formDay;

  /// The plan in the form, or null for a new one.
  final PlanEvent? editing;

  String get today => data.today;
  List<String> get days => weekDays(shownDay);
  bool get isThisWeek => days.contains(today);
  String get weekText =>
      '${shortDate(days.first)} – ${shortDate(days.last)} ${yearOf(days.last)}';

  List<PlanEvent> plansOn(String day) => eventsOn(data.events, day);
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
  String? _shownDay;
  String? _openDay;
  String? _formDay;
  PlanEvent? _editing;

  @override
  CalendarState stateFor(AppData data) => CalendarState(
    data: data,
    shownDay: _shownDay ?? data.today,
    openDay: _openDay,
    formDay: _formDay,
    editing: _editing,
  );

  void showPreviousWeek() => _show(addDays(state.shownDay, -7));
  void showNextWeek() => _show(addDays(state.shownDay, 7));
  void showThisWeek() => _show(null);

  void _show(String? day) {
    _shownDay = day;
    _openDay = null;
    closeForm();
  }

  /// Shows the details of [day] below its tile, or hides them again.
  void toggleDay(String day) {
    _openDay = _openDay == day ? null : day;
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
    _shownDay = date;
    _openDay = date;
    closeForm();
  }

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
