import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/catalogue/habits.dart' as catalogue;
import '../../domain/models/app_data.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/daily_todo.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/extra_todo.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/level.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/models/project.dart';
import '../../domain/rules/calendar_rules.dart';
import '../../domain/rules/connection_rules.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/day_rules.dart' as rules;
import '../../domain/rules/exam_rules.dart';
import '../../domain/rules/journal_rules.dart' as journal_rules;
import '../../domain/rules/late_rules.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/moon_rules.dart';
import '../../domain/rules/work_day_rules.dart';
import '../../domain/rules/xp_rules.dart';

/// Everything the Today page shows.
class TodayState {
  TodayState({required this.data, required this.now, this.newLevel});

  final AppData data;
  final DateTime now;

  /// Set for a few seconds after a level-up.
  final Level? newLevel;

  String get mainTask => data.day.mainTask;
  bool get mainTaskDone => data.day.mainTaskDone;
  late final List<ExtraTodo> extras = rules.extrasOf(data);
  int get extrasDone => extras.where((extra) => extra.isDone).length;
  Exam? get exam => nextExam(examsOf(data), data.today);

  /// Null until a mode is picked.
  DayMode? get mode => data.day.mode;
  List<Habit> get habits => mode == null ? const [] : habitsFor(mode!);
  bool isDone(Habit habit) => data.day.done.contains(habit.id);

  /// Your own to-dos of every day.
  List<DailyTodo> get dailies => data.dailies;
  bool isDailyDone(DailyTodo daily) => data.day.done.contains(daily.tickId);

  /// The main task, the habits and your own ones together.
  int get todosDone =>
      habits.where(isDone).length +
      dailies.where(isDailyDone).length +
      (mainTaskDone ? 1 : 0);
  int get todoCount => mode == null ? _ownTodoCount : todoCountOf(mode!);

  /// How many a day of this kind has.
  int todoCountOf(DayMode mode) => habitsFor(mode).length + _ownTodoCount;
  int get _ownTodoCount => dailies.length + (mainTask.isEmpty ? 0 : 1);

  int get xpToday =>
      habits.where(isDone).fold(0, (sum, habit) => sum + habit.xp);
  int get maxXp => mode == null ? 0 : maxXpFor(mode!);

  WorkYear get workYear => WorkYear(workYearOf(data.today), data.workDays);
  bool get isWorkDay => workDayOn(data, data.today) != null;

  List<Project> get lateProjects => lateProjectsOf(data);
  List<PlanEvent> get missedPlans => missedPlansOf(data);
  List<UpcomingItem> get upcoming => upcomingOf(data);

  /// The money of this month.
  late final MonthSummary month = MonthSummary(monthOf(data.today), data.money);

  /// What you wrote about today, or empty.
  String get journal => journal_rules.journalTextOf(data, data.today);

  /// What the graph shows.
  late final LifeGraph connections = connectionsOf(data);

  bool get hasLateTasks => lateProjects.isNotEmpty || missedPlans.isNotEmpty;

  /// The line of the day, and the one of the mode.
  String get starsText => [moonText, ?mode?.note].join('\n\n');

  /// Before a mode is picked, only habits that count every day are suggested.
  String get moonText => dailyLine(
    now,
    mode == null
        ? [
            for (final h in catalogue.habits)
              if (h.isEveryDay) h,
          ]
        : habits,
    data.day.done,
  );
}

final todayViewModelProvider =
    NotifierProvider.autoDispose<TodayViewModel, TodayState>(
      TodayViewModel.new,
    );

class TodayViewModel extends PageViewModel<TodayState> {
  Level? _newLevel;
  Timer? _hideLevel;
  Timer? _clock;

  @override
  TodayState build() {
    // The daily line has to change while the page stays open.
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
    ref.onDispose(() {
      _hideLevel?.cancel();
      _clock?.cancel();
    });
    return super.build();
  }

  @override
  TodayState stateFor(AppData data) => TodayState(
    data: data,
    now: ref.read(clockProvider)(),
    newLevel: _newLevel,
  );

  void chooseMode(DayMode mode) =>
      update((data) => rules.chooseMode(data, mode));

  void toggleHabit(Habit habit) {
    final before = levelFor(data.totalXp);
    update((data) => rules.toggleHabit(data, habit));
    final after = levelFor(data.totalXp);
    if (after.number > before.number) _celebrate(after);
  }

  void finishPlan(PlanEvent plan) => _changePlan(plan.copyWith(done: true));

  void movePlanToToday(PlanEvent plan) =>
      _changePlan(plan.copyWith(date: data.today));

  void _changePlan(PlanEvent plan) => update(
    (data) => data.copyWith(
      events: [for (final e in data.events) e.id == plan.id ? plan : e],
    ),
  );

  void setMainTask(String text) =>
      update((data) => rules.setMainTask(data, text));

  void toggleMainTask() => update(rules.toggleMainTask);

  void addDaily(String text) {
    final id = newId(ref);
    update((data) => rules.addDaily(data, id: id, text: text));
  }

  void toggleDaily(DailyTodo daily) =>
      update((data) => rules.toggleDaily(data, daily));

  void deleteDaily(DailyTodo daily) =>
      update((data) => rules.deleteDaily(data, daily));

  void writeJournal(String text) =>
      update((data) => journal_rules.writeJournal(data, data.today, text));

  void addExtra(String text) {
    final id = newId(ref);
    update((data) => rules.addExtra(data, id: id, text: text));
  }

  void toggleExtra(ExtraTodo extra) =>
      update((data) => rules.toggleExtra(data, extra.id));

  void deleteExtra(ExtraTodo extra) =>
      update((data) => rules.deleteExtra(data, extra.id));

  void _celebrate(Level level) {
    _showLevel(level);
    _hideLevel?.cancel();
    _hideLevel = Timer(const Duration(seconds: 3), () => _showLevel(null));
  }

  void _showLevel(Level? level) {
    _newLevel = level;
    refresh();
  }
}
