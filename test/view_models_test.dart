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
import 'package:sri_os/domain/models/habit.dart';
import 'package:sri_os/domain/models/job_application.dart';
import 'package:sri_os/domain/models/project.dart';
import 'package:sri_os/domain/models/uni_application.dart';
import 'package:sri_os/domain/rules/calendar_rules.dart';
import 'package:sri_os/features/calendar/calendar_view_model.dart';
import 'package:sri_os/features/content/content_view_model.dart';
import 'package:sri_os/features/exams/exams_view_model.dart';
import 'package:sri_os/features/goals/goals_view_model.dart';
import 'package:sri_os/features/jobs/jobs_view_model.dart';
import 'package:sri_os/features/money/money_view_model.dart';
import 'package:sri_os/features/projects/projects_view_model.dart';
import 'package:sri_os/features/settings/settings_view_model.dart';
import 'package:sri_os/features/today/today_view_model.dart';
import 'package:sri_os/features/today/what_if_view_model.dart';
import 'package:sri_os/features/uni/uni_view_model.dart';
import 'package:sri_os/features/weekly/weekly_view_model.dart';

import 'support/fakes.dart';

Habit habit(String id) => habits.firstWhere((h) => h.id == id);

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
    expect(state().habits, hasLength(7));
    expect(state().streak, 1);

    viewModel.toggleHabit(habit('german'));
    expect(state().xpToday, 15);
    expect(state().newLevel!.badge, 'Spark');
    expect(store.values['sri_total_xp'], '110');

    for (final habit in state().habits) {
      if (!state().isDone(habit)) viewModel.toggleHabit(habit);
    }
    expect(state().allDone, isTrue);
    expect(state().xpToday, state().maxXp);

    // Another mode keeps the ticks it shares. The code question is not part of
    // an exam day, so its XP goes back.
    viewModel.chooseMode(DayMode.exam);
    expect(state().xpToday, 70);
    expect(state().totalXp, 95 + 70);
    expect(store.values['sri_week_xp'], '{"2026-12-21":70}');
    viewModel.chooseMode(DayMode.work);
    expect(state().isDone(habit('code')), isFalse);
  });

  test('a new day starts while the app is open', () async {
    final clock = FakeClock(testNow);
    final store = MemoryStore();
    final container = await testContainer(store: store, clock: clock);
    _open(container, todayViewModelProvider);
    final viewModel = container.read(todayViewModelProvider.notifier);
    viewModel.chooseMode(DayMode.free);
    viewModel.toggleHabit(habit('german'));
    viewModel.addExtra('Salon');
    viewModel.addExtra('Going out');
    viewModel.toggleExtra(container.read(todayViewModelProvider).extras.first);
    expect(container.read(todayViewModelProvider).extras, hasLength(2));

    clock.now = DateTime(2026, 12, 26, 0, 1);
    await container.read(appControllerProvider.notifier).refreshDay();
    final state = container.read(todayViewModelProvider);
    expect(state.mode, DayMode.free); // remembered
    expect(state.doneCount, 0);
    // The open one comes back, the one that is done does not.
    expect(state.extras.single.text, 'Going out');
    expect(state.streak, 1);
    expect(state.totalXp, 15);
    // Yesterday stays as it was.
    expect(store.values['sri_day_2026-12-25'], contains('german'));
  });

  test('Calendar: add, repeat, edit and delete a plan', () async {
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
    expect(state().openDay, '2026-12-29'); // shows the day of the plan
    expect(state().upcoming.any((item) => item.plan != null), isTrue);
    expect(state().plansOn('2027-01-05').single.title, 'Gym');

    viewModel.openForm('2027-01-05', state().plansOn('2027-01-05').single);
    viewModel.savePlan(title: 'Swim', date: '2026-12-29', time: '', repeat: {});
    expect(state().data.events.single.title, 'Swim');

    viewModel.openForm('2026-12-29', state().data.events.single);
    viewModel.deletePlan();
    expect(state().data.events, isEmpty);

    viewModel.savePlan(title: 'Trip', date: '2027-03-05', time: '', repeat: {});
    expect(state().month, '2027-03'); // jumps to the month of the plan
    viewModel.showThisMonth();
    expect(state().isThisMonth, isTrue);
    viewModel.showPreviousMonth();
    expect(state().month, '2026-11');
    viewModel.closeDay();
    expect(state().openDay, isNull);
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

    viewModel.addGoal(title: 'Read', target: 'x', unit: '', why: '');
    expect(state().goals.single.target, 1);
  });

  test('Projects: every edit counts as an update', () async {
    final container = await testContainer();
    _open(container, projectsViewModelProvider);
    Project first() => container.read(projectsViewModelProvider).projects.first;
    final viewModel = container.read(projectsViewModelProvider.notifier);

    expect(first().name, 'Sprichst');
    expect(first().percent, 0);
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
    viewModel.addIdea(
      contentIdeas.firstWhere((idea) => idea.format == 'YT Short'),
    );
    expect(state().tab, ContentTab.pipeline);
    expect(state().items.single.platform, 'YT');
    expect(state().ideas, 1);
    expect(state().balanceText, contains('tech'));
    viewModel.setStatus(state().items.single, ContentStatus.filmed);
    expect(state().inProgress, 1);
    viewModel.setStatus(state().items.single, ContentStatus.posted);
    expect(state().postedThisWeek, 1);
    expect(state().inProgress, 0);
    viewModel.delete(state().items.single);
    expect(state().items, isEmpty);

    // A carousel arrives with its slides, ready to edit.
    final carousel = contentIdeas.first;
    viewModel.addIdea(carousel);
    expect(state().items.single.status, ContentStatus.scripted);
    expect(state().items.single.script, contains(carousel.slides.last));
    viewModel.setScript(state().items.single, 'Mine');
    expect(state().items.single.script, 'Mine');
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
    expect(actual('study'), '3'); // two old blocks of 1.5 hours
    expect(actual('apps'), '0');

    viewModel.setActual(weeklyTargets.firstWhere((t) => t.id == 'apps'), '4');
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
    final german = habit('german');

    today.chooseMode(DayMode.work);
    today.toggleHabit(german);
    expect(count(), 13);
    today.toggleHabit(german);
    expect(count(), 12);
    today.toggleHabit(german);
    today.chooseMode(DayMode.free); // keeps the tick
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

  test('What-if grows like a tree', () async {
    final container = await testContainer();
    _open(container, whatIfViewModelProvider);
    WhatIfState state() => container.read(whatIfViewModelProvider);
    List<(String, int)> rows() => [
      for (final row in state().rows) (row.question.text, row.depth),
    ];
    final viewModel = container.read(whatIfViewModelProvider.notifier);

    viewModel.add('A?');
    viewModel.add('B?');
    final a = state().questions.first;
    viewModel.toggleAdding(a);
    expect(state().addingBelow, a.id);
    viewModel.add('A1?', parentId: a.id);
    viewModel.add('A11?', parentId: state().questions.last.id);
    expect(rows(), [('A?', 0), ('A1?', 1), ('A11?', 2), ('B?', 0)]);

    viewModel.toggleBranch(a);
    expect(rows(), [('A?', 0), ('B?', 0)]);
    viewModel.toggleSettled(a);
    expect(state().openCount, 3);
    viewModel.delete(state().questions.first);
    expect(rows(), [('B?', 0)]);
  });

  test('Money', () async {
    final container = await testContainer();
    _open(container, moneyViewModelProvider);
    MoneyState state() => container.read(moneyViewModelProvider);
    final viewModel = container.read(moneyViewModelProvider.notifier);
    bool add(String category, String amount, String date) => viewModel.addEntry(
      category: category,
      amount: amount,
      date: date,
      note: '',
    );

    expect(state().loan.total, 0); // nothing is filled in by the code
    expect(state().daysToRepayment, isNull);
    expect(add('food', 'x', '2026-12-25'), isFalse);
    expect(add('warehouse', '1.000', '2026-12-25'), isTrue);
    expect(state().summary.income, 1000);

    viewModel.setRent('100');
    expect(state().canAddRent, isTrue);
    viewModel.addRent();
    expect(state().canAddRent, isFalse);
    expect(state().summary.left, 900);

    viewModel.setLoanTotal('5,000');
    viewModel.setLoanPaid('1000');
    viewModel.setRepaymentStart('2026-12-31');
    expect(state().loan.left, 4000);
    expect(state().daysToRepayment, 6);

    expect(add('food', '12,5', '2026-11-30'), isTrue);
    expect(state().month, '2026-11'); // shows the month of the entry
    expect(state().history, hasLength(1));
    viewModel.showNextMonth();
    expect(state().history, hasLength(2));
  });

  test('Money for a group: who owes what', () async {
    final container = await testContainer();
    _open(container, moneyViewModelProvider);
    MoneyState state() => container.read(moneyViewModelProvider);
    final viewModel = container.read(moneyViewModelProvider.notifier);
    void pay(String amount, List<String> people, {bool withMe = true}) =>
        viewModel.addEntry(
          category: 'food',
          amount: amount,
          date: '2026-12-25',
          place: ' Cafe ',
          people: people,
          withMe: withMe,
        );

    pay('30', ['Ann', 'Ben']);
    pay('8', ['ann'], withMe: false);
    expect(state().recentPlaces, ['Cafe']);
    expect(state().summary.spending, 10); // only your own part
    expect(state().owedToYou, 28);
    expect(
      {for (final share in state().money.shares) share.id},
      hasLength(3), // each has its own id
    );

    final ann = state().people.first;
    expect((ann.name, ann.left, ann.openCount), ('Ann', 18, 2));
    viewModel.addPayback(ann.shares.first.$2, '2,5');
    expect(state().people.first.left, 15.5);
    viewModel.addPayback(state().people.first.shares.first.$2, '99');
    expect(state().people.first.openCount, 1); // never more than the share
    viewModel.settle(ann);
    expect(state().people.last.isSettled, isTrue);

    final ben = state().people.first.shares.single.$2;
    viewModel.setShareAmount(ben, '12');
    expect(state().owedToYou, 12);
    expect(state().summary.spending, 8);
    viewModel.toggleSettled(state().people.first.shares.single.$2);
    expect(state().owedToYou, 0);

    viewModel.deleteEntry(state().money.entries.first);
    expect(state().money.shares, hasLength(1));
  });

  test('Jobs and Uni', () async {
    final clock = FakeClock(testNow);
    final container = await testContainer(clock: clock);
    _open(container, jobsViewModelProvider);
    _open(container, uniViewModelProvider);
    _open(container, calendarViewModelProvider);
    JobsState jobs() => container.read(jobsViewModelProvider);
    final jobsModel = container.read(jobsViewModelProvider.notifier);

    jobsModel.add('  ');
    expect(jobs().isEmpty, isTrue);
    jobsModel.showKind(JobKind.fullTime);
    jobsModel.add('Example GmbH');
    final job = jobs().withStatus(JobStatus.saved).single;
    expect(job.kind, JobKind.fullTime);
    jobsModel.setStatus(job, JobStatus.applied);
    expect(jobs().sentThisWeek, 1);
    jobsModel.edit(job, (job) => job.copyWith(interviewDate: '2026-12-26'));

    final uniModel = container.read(uniViewModelProvider.notifier);
    uniModel.add('Example Uni');
    final uni = container.read(uniViewModelProvider).unis.single;
    uniModel.edit(
      uni,
      (uni) =>
          uni.copyWith(deadline: '2026-12-27', uniAssist: UniAssistStatus.sent),
    );
    final state = container.read(uniViewModelProvider);
    expect(state.unis.single.uniAssist, UniAssistStatus.sent);
    expect(state.daysLeft(state.unis.single), 2);

    // Decided ones go last, sent ones no longer count down.
    clock.now = testNow.add(const Duration(minutes: 1));
    uniModel.add('Second Uni');
    final second = container
        .read(uniViewModelProvider)
        .unis
        .firstWhere((uni) => uni.university == 'Second Uni');
    uniModel.edit(uni, (uni) => uni.copyWith(status: UniStatus.notApplied));
    uniModel.edit(
      second,
      (uni) =>
          uni.copyWith(status: UniStatus.submitted, deadline: '2026-12-30'),
    );
    final sorted = container.read(uniViewModelProvider);
    expect(sorted.unis.map((uni) => uni.university), [
      'Second Uni',
      'Example Uni',
    ]);
    expect(sorted.daysLeft(sorted.unis.first), isNull);

    // The interview is on the calendar, a decided uni no longer.
    final titles = [
      for (final date in fixedDatesOf(
        container.read(calendarViewModelProvider).data,
      ))
        date.title,
    ];
    expect(titles, contains(contains('Example GmbH')));
    expect(titles, isNot(contains(contains('Example Uni'))));
  });

  test('Reminder: asks first, comes once, stays off when blocked', () async {
    final clock = FakeClock(testNow);
    final notifier = FakeNotifier()..isAllowed = false;
    final container = await testContainer(clock: clock, notifier: notifier);
    _open(container, settingsViewModelProvider);
    final viewModel = container.read(settingsViewModelProvider.notifier);
    final app = container.read(appControllerProvider.notifier);

    expect(await viewModel.toggleReminder(), contains('blocks'));
    expect(container.read(settingsViewModelProvider).reminder.isOn, isFalse);
    notifier.isAllowed = true;
    await viewModel.toggleReminder();
    viewModel.setReminderTime('10:30');

    app.remind();
    expect(notifier.shown, isEmpty);
    clock.now = DateTime(2026, 12, 25, 10, 30);
    app.remind();
    app.remind();
    expect(notifier.shown, hasLength(1));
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

    expect(await viewModel.importBackup(), contains('imported'));
    expect(container.read(settingsViewModelProvider).totalXp, 700);
    expect(store.values['sri_streak'], '4');

    file = 'broken';
    expect(await viewModel.importBackup(), contains('Invalid'));
    expect(container.read(settingsViewModelProvider).totalXp, 700);

    await viewModel.resetEverything();
    expect(container.read(settingsViewModelProvider).totalXp, 0);
    expect(store.values, {'other': 'x'});
  });
}
