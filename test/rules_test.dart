import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/domain/catalogue/habits.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/day_log.dart';
import 'package:sri_os/domain/models/day_mode.dart';
import 'package:sri_os/domain/models/exam.dart';
import 'package:sri_os/domain/models/plan_event.dart';
import 'package:sri_os/domain/models/project.dart';
import 'package:sri_os/domain/rules/calendar_rules.dart';
import 'package:sri_os/domain/rules/dates.dart';
import 'package:sri_os/domain/rules/day_rules.dart';
import 'package:sri_os/domain/rules/exam_rules.dart';
import 'package:sri_os/domain/rules/moon_rules.dart';
import 'package:sri_os/domain/rules/project_rules.dart';
import 'package:sri_os/domain/rules/streak_rules.dart';
import 'package:sri_os/domain/rules/xp_rules.dart';

AppData _on(String today) => AppData(day: DayLog(date: today));

void main() {
  test('dates', () {
    expect(daysBetween('2026-12-25', '2027-02-16'), 53);
    expect(addDays('2026-12-31', 1), '2027-01-01');
    expect(weekKeyOf('2026-12-27'), '2026-12-21'); // a Sunday
    expect(weekKeyOf('2026-12-28'), '2026-12-28');
    expect(weekDays('2027-01-03').first, '2026-12-28');
    expect(weekDays('2027-01-03').last, '2027-01-03');
    expect(longDate('2026-12-25'), 'Friday, 25 December');
    expect([4, 5, 12, 18].map(greeting), [
      'Good evening',
      'Good morning',
      'Good afternoon',
      'Good evening',
    ]);
    expect([3, 0, -116].map(deadlineLabel), [
      '3d left',
      'due today',
      '116d overdue',
    ]);
  });

  test('jokers cover up to two missed days a month', () {
    expect(coverMissedDays('2027-01-10', '2027-01-11', []), isEmpty);
    expect(coverMissedDays('2027-01-10', '2027-01-12', []), ['2027-01-11']);
    expect(coverMissedDays('2027-01-10', '2027-01-14', []), isNull);
    expect(
      coverMissedDays('2027-01-10', '2027-01-12', ['2027-01-03', '2027-01-05']),
      isNull,
    );
    // Each missed day uses the jokers of its own month.
    expect(coverMissedDays('2027-01-29', '2027-02-03', []), hasLength(4));
    expect(jokersLeft(['2027-01-03'], '2027-01-20'), 1);
    expect(jokersLeft(['2027-01-03'], '2027-02-01'), 2);
  });

  test('the streak grows, survives with a joker, and ends without one', () {
    final data = _on('2027-01-11')
        .copyWith(streak: 5, lastActive: '2027-01-10');
    expect(chooseMode(data, DayMode.work).streak, 6);
    // Switching the mode on the same day does not count twice.
    expect(chooseMode(chooseMode(data, DayMode.work), DayMode.free).streak, 6);

    final missedOne = openDay(
      data.copyWith(day: const DayLog(date: '2027-01-12')),
    );
    expect(missedOne.jokerDays, ['2027-01-11']);
    expect(chooseMode(missedOne, DayMode.work).streak, 6);

    final missedThree = openDay(
      data.copyWith(day: const DayLog(date: '2027-01-14')),
    );
    expect(missedThree.streak, 0);
    expect(missedThree.jokerDays, isEmpty);
    expect(chooseMode(missedThree, DayMode.work).streak, 1);
  });

  test('ticking a habit moves XP in and out', () {
    final german = habits.first;
    var data = chooseMode(_on('2026-12-25'), DayMode.work);
    data = toggleHabit(data, german);
    expect(data.totalXp, 15);
    expect(data.weekXp, {'2026-12-21': 15});
    expect(data.day.done, {'german'});
    data = toggleHabit(data, german);
    expect(data.totalXp, 0);
    expect(data.weekXp, {'2026-12-21': 0});
    expect(data.day.done, isEmpty);
  });

  test('levels and XP limits', () {
    expect([0, 100, 101, 1500, 1501, 20000].map((xp) => levelFor(xp).number), [
      1,
      1,
      2,
      5,
      6,
      6,
    ]);
    expect(levelAfter(levelFor(20000)), isNull);
    expect(DayMode.values.map(maxXpFor), [45, 165, 130]);
    expect([0, 200, 400, 600, 800].map(weekGrade), ['D', 'C', 'B', 'A', 'S']);
  });

  test('habit ids are unique', () {
    expect({for (final h in habits) h.id}, hasLength(habits.length));
  });

  test('exams', () {
    const today = '2026-12-25';
    final exams = examsOf(_on(today));
    expect(daysToNextExam(exams, today), 53);
    expect(hoursPerDayNeeded(exams.first, today), 0.5); // 25 h in 53 days
    expect(hoursPerDayNeeded(exams[1], today), isNull); // DS is done
    const last = Exam(id: 'x', name: 'X', date: today);
    expect(hoursPerDayNeeded(last, today), isNull);
  });

  test('projects go stale after a week, unless parked', () {
    Project project(ProjectStatus status) => Project(
      projectsOf(_on('2026-12-25')).first.info,
      ProjectProgress(status: status, lastUpdated: '2026-12-18'),
    );
    expect(isStale(project(ProjectStatus.onTrack), '2026-12-25'), isTrue);
    expect(isStale(project(ProjectStatus.onTrack), '2026-12-24'), isFalse);
    expect(isStale(project(ProjectStatus.paused), '2026-12-25'), isFalse);
  });

  test('calendar', () {
    const events = [
      // A Tuesday, repeating on Tuesday and Thursday.
      PlanEvent(
        id: 1,
        title: 'A',
        date: '2026-12-29',
        time: '18:00',
        repeat: {1, 3},
      ),
      PlanEvent(id: 2, title: 'B', date: '2026-12-31', time: '09:00'),
    ];
    List<int> on(String day) => [for (final e in eventsOn(events, day)) e.id];
    expect(on('2026-12-22'), isEmpty); // no repeats before the first date
    expect(on('2026-12-31'), [2, 1]);
    expect(on('2027-01-05'), [1]);
    expect(on('2027-01-06'), isEmpty);

    final fixed = fixedDatesOf(_on('2026-12-25')).map((d) => d.title);
    expect(fixed, contains('📚 ITSM exam'));
    expect(fixed, isNot(contains('📚 DS exam')));
    expect(fixed.where((title) => title.contains('Masters')), isEmpty);
  });

  test('moon position', () {
    // Meeus, Astronomical Algorithms, example 47.a: 133.167 degrees.
    final date = DateTime.utc(1992, 4, 12);
    expect(moonLongitude(date), closeTo(133.167, 0.5));
    expect(nakshatraOf(date).$1, 'Ashlesha');
  });

  test('the daily line picks an open habit', () {
    final german = [habits.first];
    expect(
      dailyLine(DateTime.now(), german, {}),
      contains('Do this first: German — 20 min.'),
    );
    expect(
      dailyLine(DateTime.now(), german, {'german'}),
      contains('list is done'),
    );
  });
}
