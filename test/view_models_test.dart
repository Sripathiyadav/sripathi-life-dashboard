import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app_controller.dart';
import 'package:sri_os/data/backup/file_backup_repository.dart';
import 'package:sri_os/domain/catalogue/content_plan.dart';
import 'package:sri_os/domain/catalogue/goal_ideas.dart';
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
    expect(state().totalXp, 140);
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

  test('Weekly review: saving twice keeps one review per week', () async {
    final container = await testContainer(
      store: MemoryStore({'sri_week_xp': '{"2026-12-21":420}'}),
    );
    _open(container, weeklyViewModelProvider);
    WeeklyState state() => container.read(weeklyViewModelProvider);
    final viewModel = container.read(weeklyViewModelProvider.notifier);

    expect(state().grade, 'B');
    viewModel.setActual(weeklyTargets.first, '7');
    expect(state().percentFor(weeklyTargets.first), 100);
    viewModel.save();
    viewModel.setWhatWorked('Mornings');
    viewModel.save();
    expect(state().pastReviews, hasLength(1));
    expect(state().pastReviews.single.whatWorked, 'Mornings');
    expect(state().pastReviews.single.xpEarned, 420);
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
