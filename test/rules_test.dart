import 'package:sri_os/features/today/graph_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/domain/catalogue/habits.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/day_log.dart';
import 'package:sri_os/domain/models/day_mode.dart';
import 'package:sri_os/domain/models/exam.dart';
import 'package:sri_os/domain/models/goal.dart';
import 'package:sri_os/domain/models/job_application.dart';
import 'package:sri_os/domain/models/money.dart';
import 'package:sri_os/domain/models/plan_event.dart';
import 'package:sri_os/domain/models/project.dart';
import 'package:sri_os/domain/models/reminder.dart';
import 'package:sri_os/domain/models/skip_passes.dart';
import 'package:sri_os/domain/models/what_if.dart';
import 'package:sri_os/domain/rules/journal_rules.dart';
import 'package:sri_os/domain/rules/calendar_rules.dart';
import 'package:sri_os/domain/rules/connection_rules.dart';
import 'package:sri_os/domain/rules/dates.dart';
import 'package:sri_os/domain/rules/day_rules.dart';
import 'package:sri_os/domain/rules/exam_rules.dart';
import 'package:sri_os/domain/rules/money_rules.dart';
import 'package:sri_os/domain/rules/moon_rules.dart';
import 'package:sri_os/domain/rules/numbers.dart';
import 'package:sri_os/domain/rules/project_rules.dart';
import 'package:sri_os/domain/rules/reminder_rules.dart';
import 'package:sri_os/domain/rules/streak_rules.dart';
import 'package:sri_os/domain/rules/what_if_rules.dart';
import 'package:sri_os/domain/rules/work_day_rules.dart';
import 'package:sri_os/domain/rules/xp_rules.dart';
import 'package:sri_os/domain/models/uni_application.dart';
import 'package:sri_os/domain/rules/uni_rules.dart';

AppData _on(String today) => AppData(day: DayLog(date: today));

void main() {
  test('two programs at one uni are told apart', () {
    const all = [
      UniApplication(id: 1, university: 'Uni X', program: 'Data (M.Sc.)'),
      UniApplication(id: 2, university: 'Uni X', program: 'Code (M.Eng.)'),
      UniApplication(id: 3, university: 'Uni Y', program: 'Data (M.Sc.)'),
    ];
    expect(
      [for (final uni in all) uniTitle(uni, all)],
      ['Data, Uni X', 'Code, Uni X', 'Uni Y'],
    );
  });

  test('dates', () {
    expect(daysBetween('2026-12-25', '2027-02-16'), 53);
    expect(addDays('2026-12-31', 1), '2027-01-01');
    expect(weekKeyOf('2026-12-27'), '2026-12-21'); // a Sunday
    expect(weekKeyOf('2026-12-28'), '2026-12-28');
    expect(weekDays('2027-01-03').first, '2026-12-28');
    expect(weekDays('2027-01-03').last, '2027-01-03');
    expect(longDate('2026-12-25'), 'Friday, 25 December');
    expect(addMonths('2026-12', 1), '2027-01');
    expect(addMonths('2027-01', -13), '2025-12');
    expect([3, 0, -116].map(deadlineLabel), [
      '3 days left',
      'due today',
      '116 days late',
    ]);
  });

  /// The data after the days between [lastActive] and [today] were missed.
  AppData afterMissing(
    String lastActive,
    String today, {
    int streak = 20,
    List<String> frozen = const [],
    SkipPasses passes = const SkipPasses(),
  }) => coverMissedDays(
    _on(today).copyWith(
      streak: streak,
      lastActive: lastActive,
      frozenDays: frozen,
      skipPasses: passes,
    ),
  );

  test('two freeze days a month cover missed days', () {
    expect(afterMissing('2027-01-10', '2027-01-11').frozenDays, isEmpty);
    final one = afterMissing('2027-01-10', '2027-01-12');
    expect(one.frozenDays, ['2027-01-11']);
    expect(one.streak, 20);
    // Each missed day uses the freeze days of its own month.
    final twoMonths = afterMissing('2027-01-29', '2027-02-03');
    expect(twoMonths.frozenDays, hasLength(4));
    expect(twoMonths.streak, 20);
    expect(freezeDaysLeft(['2027-01-03'], '2027-01-20'), 1);
    expect(freezeDaysLeft(['2027-01-03'], '2027-02-01'), 2);
  });

  test('then a skip pass, and then a miss costs one day, never all', () {
    const used = ['2027-01-03', '2027-01-05'];
    final pass = afterMissing(
      '2027-01-10',
      '2027-01-12',
      frozen: used,
      passes: const SkipPasses(left: 1, days: 3),
    );
    expect(pass.streak, 20);
    expect(pass.skipPasses.left, 0);
    expect(pass.skipPasses.days, 3);

    final lost = afterMissing(
      '2027-01-10',
      '2027-01-13',
      frozen: used,
      passes: const SkipPasses(days: 3),
    );
    expect(lost.streak, 18);
    expect(lost.skipPasses.days, 0);
    expect(coverMissedDays(lost).streak, 18); // a miss is only counted once
    expect(countToday(lost).streak, 19);
    expect(afterMissing('2026-12-01', '2027-01-30', streak: 5).streak, 1);
  });

  test('the streak counts a day once, and a week earns a skip pass', () {
    var data = _on('2027-01-11').copyWith(
      streak: 5,
      lastActive: '2027-01-10',
      skipPasses: const SkipPasses(days: 5),
    );
    data = chooseMode(chooseMode(data, DayMode.work), DayMode.free);
    expect(data.streak, 6);
    expect(data.skipPasses.left, 0);
    data = countToday(data.copyWith(day: const DayLog(date: '2027-01-12')));
    expect(data.streak, 7);
    expect(data.skipPasses.left, 1);
    expect(data.skipPasses.days, 0);
  });

  test('the next day starts in the mode picked last', () {
    final friday = chooseMode(_on('2026-12-25'), DayMode.exam);
    final saturday = openDay(
      friday.copyWith(day: const DayLog(date: '2026-12-26')),
    );
    expect(saturday.day.mode, DayMode.exam);
    expect(saturday.streak, 1); // opening the app is not enough
    expect(toggleHabit(saturday, habits.first).streak, 2);
  });

  test('the main task', () {
    var data = setMainTask(_on('2026-12-25'), ' Past paper ');
    expect(data.day.mainTask, 'Past paper');
    data = toggleMainTask(data);
    expect(data.day.mainTaskDone, isTrue);
    expect(data.streak, 1);
    expect(setMainTask(data, '').day.mainTaskDone, isFalse);
  });

  test('extra to-dos', () {
    var data = addExtra(_on('2026-12-25'), id: 5, text: ' Salon ');
    data = addExtra(data, id: 5, text: 'Going out');
    expect(addExtra(data, id: 9, text: '  ').extras, hasLength(2));
    expect(
      [for (final e in data.extras) (e.id, e.text)],
      [(5, 'Salon'), (6, 'Going out')],
    );
    expect(data.streak, 0);
    data = toggleExtra(data, 5);
    expect(data.streak, 1);
    expect(data.totalXp, 0);
    final evening = DateTime(2026, 12, 25, 20, 5);
    expect(
      dueReminder(data.copyWith(reminder: const Reminder(isOn: true)), evening),
      contains('Extra: Going out'),
    );
    expect(deleteExtra(data, 5).extras.single.text, 'Going out');

    // Done ones leave with their day, open ones stay for as long as it takes.
    List<String> on(AppData data, String day) => [
      for (final e in extrasOf(data.copyWith(day: DayLog(date: day)))) e.text,
    ];
    expect(on(data, '2026-12-25'), ['Salon', 'Going out']);
    expect(on(data, '2026-12-26'), ['Going out']);
    expect(on(data, '2027-02-01'), ['Going out']);
    expect(on(deleteExtra(data, 6), '2026-12-26'), isEmpty);
    expect(extrasOf(toggleExtra(data, 5)).first.isDone, isFalse);
  });

  test('ticking a habit moves XP in and out', () {
    final german = habits.firstWhere((h) => h.id == 'german');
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
    expect(DayMode.values.map(maxXpFor), [85, 125, 90]);
    expect([0, 200, 400, 600, 800].map(weekGrade), ['D', 'C', 'B', 'A', 'S']);
  });

  test('habit ids are unique', () {
    expect({for (final h in habits) h.id}, hasLength(habits.length));
  });

  test('exams', () {
    const today = '2026-12-25';
    final exams = examsOf(_on(today));
    expect(nextExam(exams, today)!.date, '2027-02-16');
    expect(nextExam(exams, '2027-02-17'), isNull);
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
    expect(fixed, contains('ITSM exam'));
    expect(fixed, isNot(contains('DS exam')));
    expect(fixed.where((title) => title.contains('Masters')), isEmpty);
  });

  test('moon position', () {
    // Meeus, Astronomical Algorithms, example 47.a: 133.167 degrees.
    final date = DateTime.utc(1992, 4, 12);
    expect(moonLongitude(date), closeTo(133.167, 0.5));
    expect(nakshatraOf(date).$1, 'Ashlesha');
  });

  test('amounts', () {
    expect(amountText(1234.5), '1,234.50');
    expect(amountText(999), '999');
    expect(amountText(1234567), '1,234,567');
    expect(amountText(1234567, indian: true), '12,34,567');
    expect(euros(-20), '-€20');
    expect(
      ['1.000', '1,000', '10,00,000', '12,5', '1.234,56', 'x'].map(parseAmount),
      [1000, 1000, 1000000, 12.5, 1234.56, null],
    );
  });

  test('a month of money', () {
    MoneyEntry entry(String date, String category, num amount) =>
        MoneyEntry(id: 1, date: date, category: category, amount: amount);
    final month = MonthSummary(
      '2026-12',
      Money(
        entries: [
          entry('2026-12-01', 'warehouse', 100),
          entry('2026-12-02', 'food', 10),
          entry('2026-12-03', 'rent', 40),
          entry('2026-12-04', 'food', 15),
          entry('2026-11-30', 'food', 99),
        ],
      ),
    );
    expect(month.income, 100);
    expect(month.spending, 65);
    expect(month.left, 35);
    expect(month.hasRent, isTrue);
    expect(
      [
        for (final (category, total) in month.spendingByCategory)
          (category.id, total),
      ],
      [('rent', 40), ('food', 25)],
    );
  });

  test('Work marks today, and changing it takes only today away', () {
    var data = markWorkDay(_on('2026-12-25'), '2026-12-24');
    List<String> dates() => [for (final day in data.workDays) day.date];

    data = chooseMode(chooseMode(data, DayMode.work), DayMode.work);
    expect(dates(), ['2026-12-24', '2026-12-25']);
    data = markWorkDay(data, '2026-12-25', isHalf: true);
    expect(chooseMode(data, DayMode.work).workDays.last.isHalf, isTrue);
    data = chooseMode(data, DayMode.free);
    expect(dates(), ['2026-12-24']);

    // Added by hand on a free day: another mode leaves it.
    data = markWorkDay(data, '2026-12-25');
    expect(chooseMode(data, DayMode.exam).workDays, hasLength(2));
  });

  test('a day that starts in Work by itself is not counted', () {
    final data = openDay(
      chooseMode(
        _on('2026-12-25'),
        DayMode.work,
      ).copyWith(day: const DayLog(date: '2026-12-26')),
    );
    expect(data.day.mode, DayMode.work);
    expect(data.workDays.single.date, '2026-12-25');
    expect(chooseMode(data, DayMode.work).workDays, hasLength(2));
  });

  test('140 work days per calendar year, halves count half', () {
    var data = _on('2026-12-25');
    for (final date in ['2025-12-31', '2026-01-01', '2026-12-31']) {
      data = markWorkDay(data, date);
    }
    data = markWorkDay(data, '2026-01-02', isHalf: true);
    data = markWorkDay(data, '2026-01-01'); // again
    final year = WorkYear(2026, data.workDays);
    expect((year.used, year.left, year.over), (2.5, 137.5, 0));
    expect(year.byMonth, {'2026-01': 1.5, '2026-12': 1.0});
    expect(workDaysText(year.used), '2.5');
    expect(WorkYear(2025, data.workDays).used, 1);

    for (var i = 0; i < 141; i++) {
      data = markWorkDay(data, addDays('2027-01-01', i));
    }
    final full = WorkYear(2027, data.workDays);
    expect((full.left, full.over), (0, 1));
  });

  test('a group bill: only your part is spending, the rest is owed', () {
    const bill = MoneyEntry(
      id: 1,
      date: '2026-12-02',
      category: 'food',
      amount: 10,
      place: 'Cafe',
    );
    const solo = MoneyEntry(
      id: 2,
      date: '2026-12-03',
      category: 'food',
      amount: 5,
      place: 'cafe',
    );
    const money = Money(
      entries: [bill, solo],
      shares: [
        MoneyShare(id: 1, entryId: 1, person: 'Ann', amount: 3.33),
        MoneyShare(id: 2, entryId: 1, person: 'Ben', amount: 3.33, paidBack: 1),
        MoneyShare(id: 3, entryId: 9, person: 'Nobody', amount: 50),
      ],
    );
    expect(ownPartOf(money, bill), 3.34);
    final month = MonthSummary('2026-12', money);
    expect(month.spending, 8.34);
    expect(month.spendingByPlace, [('cafe', 8.34)]);
    expect(
      [for (final person in debtsOf(money)) (person.name, person.left)],
      [('Ann', 3.33), ('Ben', 2.33)],
    );
  });

  test('a bill splits to the cent', () {
    expect(splitEvenly(10, 3), [3.34, 3.33, 3.33]);
    expect(splitEvenly(9, 3), [3, 3, 3]);
    expect(namesIn(' Ann, ben,,ann ; Cem'), ['Ann', 'ben', 'Cem']);
    expect(
      const MoneyShare(
        id: 1,
        entryId: 1,
        person: 'Ann',
        amount: 0.3,
        paidBack: 0.1,
      ).left,
      0.2,
    );
  });

  test('a month is shown in whole weeks', () {
    final december = monthGrid('2026-12');
    expect(december.first, '2026-11-30');
    expect(december.last, '2027-01-03');
    expect(december, hasLength(35));
    expect(monthGrid('2027-02'), hasLength(28)); // starts on a Monday
  });

  test('upcoming: all months, repeating plans once', () {
    final data = _on('2026-12-25').copyWith(
      events: const [
        PlanEvent(id: 1, title: 'Later', date: '2027-03-01'),
        PlanEvent(id: 2, title: 'Past', date: '2026-12-24'),
        PlanEvent(id: 3, title: 'Shift', date: '2026-12-01', repeat: {0, 3}),
        PlanEvent(id: 4, title: 'Done', date: '2026-12-26', done: true),
        PlanEvent(id: 5, title: 'Noon', date: '2026-12-25', time: '12:00'),
        PlanEvent(id: 6, title: 'Early', date: '2026-12-25', time: '08:00'),
      ],
    );
    expect(
      [
        for (final item in upcomingOf(data))
          if (item.plan case final plan?) (plan.title, item.date),
      ],
      [
        ('Early', '2026-12-25'),
        ('Noon', '2026-12-25'),
        ('Shift', '2026-12-28'),
        ('Later', '2027-03-01'),
      ],
    );
    expect(
      upcomingOf(data)
          .any((item) => item.fixed?.title.contains('ITSM') == true),
      isTrue,
    );
    expect(repeatText(data.events[2]), 'every Mon, Thu');
  });

  test('the graph links single items, never sections', () {
    final graph = connectionsOf(
      _on('2026-12-25').copyWith(
        goals: const [
          Goal(id: 1, title: 'Pass ITSM', target: 1),
          Goal(id: 2, title: 'Study', target: 9, habitId: 'german'),
          Goal(id: 3, title: 'Old', target: 1, current: 1),
        ],
        events: const [
          PlanEvent(id: 1, title: 'German class', date: '2026-12-28'),
          PlanEvent(id: 2, title: 'Call Example', date: '2026-12-29'),
        ],
        jobs: const [JobApplication(id: 1, company: 'Example GmbH')],
        whatIfs: const [
          WhatIf(id: 1, text: 'What if A?'),
          WhatIf(id: 2, parentId: 1, text: 'And then?'),
        ],
        money: const Money(
          entries: [
            MoneyEntry(
              id: 1,
              date: '2026-12-01',
              category: 'food',
              amount: 9,
              place: 'Cafe',
            ),
            MoneyEntry(
              id: 2,
              date: '2026-12-02',
              category: 'food',
              amount: 9,
              place: 'cafe',
            ),
          ],
          shares: [MoneyShare(id: 1, entryId: 2, person: 'Ann', amount: 3)],
        ),
      ),
    );
    bool linked(String a, String b) =>
        graph.links.any((link) => link.touches(a) && link.touches(b));
    expect(linked('goal:1', 'exam:s1'), isTrue);
    expect(linked('exam:s1', 'center:me'), isTrue);
    expect(linked('goal:1', 'center:me'), isFalse); // through its exam
    expect(linked('goal:2', 'habit:german'), isTrue);
    expect(linked('plan:1', 'project:german'), isTrue);
    expect(linked('plan:2', 'job:1'), isTrue);
    expect(linked('job:1', 'project:werkstudent'), isTrue);
    expect(linked('whatIf:1', 'whatIf:2'), isTrue);
    expect(linked('person:ann', 'money:2'), isTrue);
    expect(linked('goal:1', 'goal:2'), isFalse);

    final ids = {for (final node in graph.nodes) node.id};
    expect(ids, isNot(contains('goal:3'))); // reached
    expect(ids, isNot(contains('money:1'))); // the same cafe
    expect(
      graph.links.every((l) => ids.contains(l.from) && ids.contains(l.to)),
      isTrue,
    );
    // Only the habit that counts a goal.
    expect(ids.where((id) => id.startsWith('habit:')), ['habit:german']);
    // Every item leads to the centre.
    for (final id in ids) {
      var at = id;
      for (var step = 0; at != 'center:me'; step++) {
        expect(step, lessThan(ids.length), reason: id);
        at = graph.links.firstWhere((link) => link.from == at).to;
      }
    }
    expect(graph.isJustStarted, isFalse);
    expect(connectionsOf(_on('2026-12-25')).isJustStarted, isTrue);

    final places = graphPositions(graph);
    expect(places.keys.toSet(), ids);
    expect(places.values.toSet(), hasLength(ids.length));
    expect(places['center:me'], const Offset(0.5, 0.5));
    double apart(String a, String b) => (places[a]! - places[b]!).distance;
    expect(
      apart('whatIf:1', 'whatIf:2'),
      lessThan(apart('whatIf:1', 'exam:s1')),
    );
  });

  test('a name is mentioned as a whole word', () {
    expect(mentions('German class', 'German A2/B2'), isTrue);
    expect(mentions('Yes, it works', 'ES'), isFalse);
    expect(mentions('ES past paper', 'ES'), isTrue);
    expect(mentions('University visit', 'University of X'), isFalse);
    expect(mentions('Anything', ' '), isFalse);
  });

  test('a daily to-do comes back the next day and gives no XP', () {
    var data = addDaily(
      const AppData(day: DayLog(date: '2026-12-25')),
      id: 7,
      text: ' Read ',
    );
    data = addDaily(data, id: 8, text: '  '); // nothing typed
    expect(data.dailies.single.text, 'Read');
    data = toggleDaily(data, data.dailies.single);
    expect(data.day.done, {'daily:7'});
    expect(data.totalXp, 0);
    expect(toggleDaily(data, data.dailies.single).day.done, isEmpty);
    final tomorrow = openDay(
      data.copyWith(day: const DayLog(date: '2026-12-26')),
    );
    expect(tomorrow.dailies.single.text, 'Read');
    expect(tomorrow.day.done, isEmpty);
    final without = deleteDaily(data, data.dailies.single);
    expect(without.dailies, isEmpty);
    expect(without.day.done, isEmpty);
  });

  test('the journal has one entry per day', () {
    var data = const AppData(day: DayLog(date: '2026-12-25'));
    data = writeJournal(data, '2026-12-24', '\nSnow.\nThen tea.');
    data = writeJournal(data, '2026-12-25', 'Sun');
    data = writeJournal(data, '2026-12-25', 'Sun and wind');
    expect(data.journal, hasLength(2));
    expect(journalTextOf(data, '2026-12-25'), 'Sun and wind');
    expect(journalTextOf(data, '2026-12-23'), isEmpty);
    List<String> earlier(String search) => [
      for (final entry in earlierEntries(
        data,
        date: '2026-12-25',
        search: search,
      ))
        entry.firstLine,
    ];
    expect(earlier(''), ['Snow.']); // today has its own place
    expect(earlier('TEA'), ['Snow.']);
    expect(earlier('wind'), isEmpty);
    data = writeJournal(data, '2026-12-25', ' ');
    expect(data.journal.single.date, '2026-12-24'); // an empty one is no entry
  });

  test('deleting a what-if takes its branch along', () {
    const root = WhatIf(id: 1, text: 'a');
    const all = [
      root,
      WhatIf(id: 2, text: 'b'),
      WhatIf(id: 3, parentId: 1, text: 'c'),
      WhatIf(id: 4, parentId: 3, text: 'd'),
    ];
    expect([for (final q in withoutBranch(all, root)) q.id], [2]);
  });

  test('the reminder comes once a day and only when something is open', () {
    final evening = DateTime(2026, 12, 25, 20, 5);
    final data = chooseMode(
      _on('2026-12-25'),
      DayMode.work,
    ).copyWith(reminder: const Reminder(isOn: true));
    expect(dueReminder(data, evening), contains('ITSM'));
    expect(dueReminder(data, DateTime(2026, 12, 25, 19, 59)), isNull);
    expect(
      dueReminder(data.copyWith(reminder: const Reminder()), evening),
      isNull,
    );
    expect(
      dueReminder(
        data.copyWith(
          reminder: const Reminder(isOn: true, lastShown: '2026-12-25'),
        ),
        evening,
      ),
      isNull,
    );
    final done = habitsFor(DayMode.work).fold(data, toggleHabit);
    expect(dueReminder(done, evening), isNull);
  });

  test('the daily line picks an open habit', () {
    final german = [habits.firstWhere((h) => h.id == 'german')];
    expect(
      dailyLine(DateTime.now(), german, {}),
      contains('Do this first: German reading/writing — 15 min.'),
    );
    expect(
      dailyLine(DateTime.now(), german, {'german'}),
      contains('list is done'),
    );
  });
}
