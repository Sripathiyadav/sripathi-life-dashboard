import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app_controller.dart';
import 'package:sri_os/data/backup/file_backup_repository.dart';
import 'package:sri_os/domain/catalogue/content_plan.dart';
import 'package:sri_os/domain/catalogue/goal_ideas.dart';
import 'package:sri_os/domain/catalogue/habits.dart';
import 'package:sri_os/domain/catalogue/weekly_review_options.dart';
import 'package:sri_os/domain/models/content_item.dart';
import 'package:sri_os/domain/models/day_mode.dart';
import 'package:sri_os/domain/models/project.dart';
import 'package:sri_os/features/calendar/calendar_view_model.dart';
import 'package:sri_os/features/content/content_view_model.dart';
import 'package:sri_os/features/exams/exams_view_model.dart';
import 'package:sri_os/features/goals/goals_view_model.dart';
import 'package:sri_os/features/projects/projects_view_model.dart';
import 'package:sri_os/features/settings/settings_view_model.dart';
import 'package:sri_os/features/today/today_view_model.dart';
import 'package:sri_os/features/weekly/weekly_view_model.dart';

import 'support/fakes.dart';

/// Keeps a view model alive, like an open page does.
void _open(ProviderContainer container, ProviderListenable<Object?> page) =>
    container.listen(page, (_, _) {});

void main() {
  test('Today: XP, level-up and saving', () async {
    final store = MemoryStore({'sri_total_xp': '95'});
    final container = await testContainer(store: store);
    _open(container, todayViewModelProvider);
    TodayState state() => container.read(todayViewModelProvider);
    final viewModel = container.read(todayViewModelProvider.notifier);

    expect(state().greetingText, 'Good morning, Sri 👋');
    expect(state().habits, isEmpty);

    viewModel.chooseMode(DayMode.work);
    expect(state().habits, hasLength(5));
    expect(state().streak, 1);

    viewModel.toggleHabit(state().habits.first);
    expect(state().xpToday, 15);
    expect(state().newLevel!.badge, 'Spark');
    expect(store.values['sri_total_xp'], '110');

    for (final habit in state().habits.skip(1)) {
      viewModel.toggleHabit(habit);
    }
    expect(state().allDone, isTrue);
    expect(state().xpToday, state().maxXp);

    viewModel.resetDay();
    expect(state().mode, isNull);
    expect(state().totalXp, 95); // the XP goes back with the ticks
    expect(store.values['sri_week_xp'], '{"2026-12-21":0}');

    // Ticking again in another mode earns the XP once.
    viewModel.chooseMode(DayMode.free);
    viewModel.toggleHabit(state().habits.first);
    viewModel.chooseMode(DayMode.exam);
    viewModel.toggleHabit(state().habits.first);
    expect(state().totalXp, 110);
  });

  test('a new day starts while the app is open', () async {
    final clock = FakeClock(testNow);
    final store = MemoryStore();
    final container = await testContainer(store: store, clock: clock);
    _open(container, todayViewModelProvider);
    final viewModel = container.read(todayViewModelProvider.notifier);
    viewModel.chooseMode(DayMode.free);
    viewModel.toggleHabit(container.read(todayViewModelProvider).habits.first);

    clock.now = DateTime(2026, 12, 26, 0, 1);
    await container.read(appControllerProvider.notifier).refreshDay();
    final state = container.read(todayViewModelProvider);
    expect(state.mode, isNull);
    expect(state.streak, 1);
    expect(state.totalXp, 15);
    // Yesterday stays as it was.
    expect(store.values['sri_day_2026-12-25'], contains('german'));
  });

  test('Week: add, repeat, edit and delete a plan', () async {
    final container = await testContainer();
    _open(container, calendarViewModelProvider);
    CalendarState state() => container.read(calendarViewModelProvider);
    final viewModel = container.read(calendarViewModelProvider.notifier);

    viewModel.openForm('2026-12-25');
    viewModel.savePlan(title: '  ', date: '2026-12-25', time: '', repeat: {});
    expect(state().data.events, isEmpty);

    viewModel.savePlan(
      title: ' Gym ',
      date: '2026-12-29',
      time: '18:00',
      repeat: {1},
    );
    expect(state().formDay, isNull);
    expect(state().days.first, '2026-12-28'); // jumps to the plan's week
    expect(state().plansOn('2027-01-05').single.title, 'Gym');

    viewModel.openForm('2027-01-05', state().plansOn('2027-01-05').single);
    viewModel.savePlan(title: 'Swim', date: '2026-12-29', time: '', repeat: {});
    expect(state().data.events.single.title, 'Swim');

    viewModel.openForm('2026-12-29', state().data.events.single);
    viewModel.deletePlan();
    expect(state().data.events, isEmpty);

    viewModel.showThisWeek();
    expect(state().isThisWeek, isTrue);
    viewModel.showPreviousWeek();
    expect(state().weekText, '14 Dec – 20 Dec 2026');
  });

  test('Goals', () async {
    final container = await testContainer();
    _open(container, goalsViewModelProvider);
    GoalsState state() => container.read(goalsViewModelProvider);
    final viewModel = container.read(goalsViewModelProvider.notifier);

    viewModel.addIdea(goalIdeas.first);
    expect(state().ideas, hasLength(goalIdeas.length - 1));
    viewModel.raise(state().goals.single);
    viewModel.raise(state().goals.single); // stops at the target
    expect(state().goals.single.current, 1);
    expect(state().reachedCount, 1);
    viewModel.lower(state().goals.single);
    viewModel.lower(state().goals.single); // stops at 0
    expect(state().goals.single.current, 0);
    viewModel.delete(state().goals.single);
    expect(state().goals, isEmpty);

    viewModel.openForm();
    viewModel.addGoal(title: 'Read', target: 'x', unit: '', why: '');
    expect(state().goals.single.target, 1);
    expect(state().formOpen, isFalse);
  });

  test('Projects: every edit counts as an update', () async {
    final container = await testContainer();
    _open(container, projectsViewModelProvider);
    Project first() => container.read(projectsViewModelProvider).projects.first;
    final viewModel = container.read(projectsViewModelProvider.notifier);

    expect(first().percent, 15);
    viewModel.setPercent(first(), 60);
    viewModel.setStatus(first(), ProjectStatus.paused);
    viewModel.setDeadline(first(), '');
    expect(first().percent, 60);
    expect(first().status, ProjectStatus.paused);
    expect(first().deadline, isEmpty);
    expect(first().progress.lastUpdated, '2026-12-25');
  });

  test('Exams', () async {
    final container = await testContainer();
    _open(container, examsViewModelProvider);
    ExamsState state() => container.read(examsViewModelProvider);
    final viewModel = container.read(examsViewModelProvider.notifier);
    final itsm = state().exams.first;

    expect(state().hoursTarget, 50); // DS is done and does not count
    viewModel.setStudyHours(itsm, '2,5');
    expect(state().hoursStudied, 2.5);
    viewModel.setTargetHours(itsm, '');
    expect(state().exams.first.targetHours, 25);
    viewModel.setDate(itsm, '');
    expect(state().noDates, isTrue);
    viewModel.toggleDone(state().exams[1]);
    expect(state().openExams, hasLength(3));
  });

  test('Content', () async {
    final container = await testContainer();
    _open(container, contentViewModelProvider);
    ContentState state() => container.read(contentViewModelProvider);
    final viewModel = container.read(contentViewModelProvider.notifier);

    viewModel.showTab(ContentTab.ideas);
    viewModel.addIdea(contentIdeas[1]);
    expect(state().tab, ContentTab.pipeline);
    expect(state().items.single.platform, 'YT');
    expect(state().ideas, 1);
    viewModel.setStatus(state().items.single, ContentStatus.filmed);
    expect(state().inProgress, 1);
    viewModel.setStatus(state().items.single, ContentStatus.posted);
    expect(state().postedThisWeek, 1);
    expect(state().inProgress, 0);
    viewModel.delete(state().items.single);
    expect(state().items, isEmpty);
  });

  test('Weekly review: counts the week and asks one question at a time', () async {
    final store = MemoryStore({
      'sri_week_xp': '{"2026-12-21":420}',
      'sri_day_2026-12-20': '{"mode":"free","checked":{"german":true}}',
      'sri_day_2026-12-22':
          '{"mode":"exam","checked":{"german":true,"study1":true}}',
      'sri_day_2026-12-24':
          '{"mode":"free","checked":{"german":true,"gym":true,"study1":true}}',
    });
    final container = await testContainer(store: store);
    _open(container, weeklyViewModelProvider);
    WeeklyState state() => container.read(weeklyViewModelProvider);
    final viewModel = container.read(weeklyViewModelProvider.notifier);
    String actual(String id) =>
        state().actualText(weeklyTargets.firstWhere((t) => t.id == id));

    expect(state().isLoading, isTrue);
    await pumpEventQueue();
    expect(state().grade, 'B');
    expect(state().question, ReviewQuestion.numbers);
    expect(actual('german'), '2'); // last Sunday is another week
    expect(actual('gym'), '1');
    expect(actual('study'), '3');
    expect(actual('apps'), '0');

    viewModel.setActual(weeklyTargets[1], '4');
    viewModel.next();
    expect(state().question, ReviewQuestion.whatWorked);
    viewModel.setWhatWorked('Mornings');
    viewModel.next();
    viewModel.back();
    expect(state().question, ReviewQuestion.whatWorked);
    for (var i = 0; i < 5; i++) {
      viewModel.next();
    }
    expect(state().question, isNull);

    final saved = state().data.weeklyReviews.single;
    expect(saved.whatWorked, 'Mornings');
    expect(saved.actuals['apps'], '4');
    expect(saved.actuals['german'], '2');
    expect(saved.xpEarned, 420);
    expect(state().pastReviews, isEmpty);

    // Coming back goes on with the first open question.
    final later = await testContainer(store: store);
    _open(later, weeklyViewModelProvider);
    expect(
      later.read(weeklyViewModelProvider).question,
      ReviewQuestion.whatBroke,
    );
    await pumpEventQueue();
  });

  test('Goals count themselves, once a day', () async {
    final clock = FakeClock(testNow);
    final container = await testContainer(
      clock: clock,
      // A goal of the React version, which knew no habits.
      store: MemoryStore({
        'sri_goals':
            '[{"title":"Study German on 300 days","target":300,'
            '"unit":"days","why":"","id":1,"current":12}]',
      }),
    );
    _open(container, todayViewModelProvider);
    _open(container, goalsViewModelProvider);
    final today = container.read(todayViewModelProvider.notifier);
    num count() => container.read(goalsViewModelProvider).goals.first.current;
    final german = habits.firstWhere((h) => h.id == 'german');

    today.chooseMode(DayMode.work);
    today.toggleHabit(german);
    expect(count(), 13);
    today.toggleHabit(german);
    expect(count(), 12);
    today.toggleHabit(german);
    today.resetDay();
    expect(count(), 12);
    today.chooseMode(DayMode.free);
    today.toggleHabit(german); // ticked again after switching the mode
    expect(count(), 13);

    // A goal added after the tick still counts today.
    container
        .read(goalsViewModelProvider.notifier)
        .addGoal(
          title: 'Vocabulary',
          target: '50',
          unit: 'days',
          why: '',
          habitId: 'german',
        );
    expect(container.read(goalsViewModelProvider).goals.last.current, 1);

    clock.now = DateTime(2026, 12, 26, 9);
    await container.read(appControllerProvider.notifier).refreshDay();
    today.chooseMode(DayMode.work);
    today.toggleHabit(german);
    expect(count(), 14);
  });

  test('Late: overdue projects and missed plans', () async {
    final container = await testContainer(
      store: MemoryStore({
        'sri_projects':
            '{"german":{"deadline":"2026-12-24"},'
            '"werkstudent":{"deadline":"2026-12-25"}}',
        'sri_events':
            '[{"title":"Shift","date":"2026-12-14","time":"","repeat":[0],"id":1},'
            '{"title":"Call","date":"2026-12-23","time":"","repeat":[],"id":2},'
            '{"title":"Post","date":"2026-12-22","time":"","repeat":[],"id":3},'
            '{"title":"Now","date":"2026-12-25","time":"","repeat":[],"id":4}]',
      }),
    );
    _open(container, todayViewModelProvider);
    TodayState state() => container.read(todayViewModelProvider);
    final viewModel = container.read(todayViewModelProvider.notifier);

    final late = [for (final p in state().lateProjects) p.info.id];
    expect(late, contains('german'));
    expect(late, isNot(contains('werkstudent'))); // due today is not late
    expect([for (final p in state().missedPlans) p.title], ['Post', 'Call']);

    viewModel.finishPlan(state().missedPlans.first);
    viewModel.movePlanToToday(state().missedPlans.single);
    expect(state().missedPlans, isEmpty);
    expect(state().data.events[1].date, '2026-12-25');
    expect(state().data.events[2].done, isTrue);
  });

  test('Settings: import, wrong file, reset', () async {
    var file = '{"totalXP": 700, "streak": 4, "lastActive": "2026-12-24"}';
    final store = MemoryStore({'other': 'x'});
    final container = await testContainer(
      store: store,
      backup: FileBackupRepository(pick: () async => file),
    );
    _open(container, settingsViewModelProvider);
    final viewModel = container.read(settingsViewModelProvider.notifier);

    expect(await viewModel.importBackup(), contains('✅'));
    expect(container.read(settingsViewModelProvider).totalXp, 700);
    expect(store.values['sri_streak'], '4');

    file = 'broken';
    expect(await viewModel.importBackup(), contains('❌'));
    expect(container.read(settingsViewModelProvider).totalXp, 700);

    await viewModel.resetEverything();
    expect(container.read(settingsViewModelProvider).totalXp, 0);
    expect(store.values, {'other': 'x'});
  });
}
