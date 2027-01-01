import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/data/app_data_codec.dart';
import 'package:sri_os/data/backup/file_backup_repository.dart';
import 'package:sri_os/data/local/local_app_data_repository.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/appearance.dart';
import 'package:sri_os/domain/models/content_item.dart';
import 'package:sri_os/domain/models/daily_todo.dart';
import 'package:sri_os/domain/models/day_log.dart';
import 'package:sri_os/domain/models/day_mode.dart';
import 'package:sri_os/domain/models/extra_todo.dart';
import 'package:sri_os/domain/models/job_application.dart';
import 'package:sri_os/domain/models/journal_entry.dart';
import 'package:sri_os/domain/models/money.dart';
import 'package:sri_os/domain/models/project.dart';
import 'package:sri_os/domain/models/reminder.dart';
import 'package:sri_os/domain/models/skip_passes.dart';
import 'package:sri_os/domain/models/uni_application.dart';
import 'package:sri_os/domain/models/what_if.dart';
import 'package:sri_os/domain/models/work_day.dart';
import 'package:sri_os/domain/rules/exam_rules.dart';
import 'package:sri_os/domain/rules/project_rules.dart';

import 'support/fakes.dart';

const _today = '2026-12-25';

/// What the React version leaves in the browser.
Map<String, String> reactStorage() => {
  'sri_total_xp': '340',
  'sri_streak': '12',
  'sri_last_active': '"2026-12-24"',
  'sri_joker_days': '["2026-12-10"]',
  'sri_day_2026-12-25':
      '{"mode":"exam","checked":{"german":true,"water":false}}',
  'sri_day_2026-12-24': '{"mode":"work","checked":{"german":true}}',
  'sri_projects':
      '{"german":{"pct":40,"status":"🟢 On track",'
      '"nextAction":"Book B1","lastUpdated":"2026-12-20"}}',
  'sri_exams':
      '{"s1":{"studyHours":6.5},"s3":{"date":"2026-07-22",'
      '"notes":"labs"}}',
  'sri_content':
      '[{"title":"Clip","pillar":"tech","format":"Reel",'
      '"status":"🎬 Filmed","platform":"IG","id":1766000000000,'
      '"createdAt":"2026-12-23"}]',
  'sri_reviews':
      '[{"weekKey":"2026-12-14","actuals":{"german":"7"},'
      '"whatWorked":"mornings","whatBroke":"","nextWeekPriority":"ITSM",'
      '"theme":"","badge":"🔥 Spark","xpEarned":210}]',
  'sri_week_xp': '{"2026-12-21":120}',
  'sri_events':
      '[{"title":"Shift","date":"2026-12-28","time":"08:00",'
      '"repeat":[0,2],"id":1766000000001}]',
  'sri_goals':
      '[{"title":"Pass ITSM","target":1,"unit":"exam","why":"",'
      '"id":1766000000002,"current":0}]',
  'other_app': 'keep me',
};

void _expectReactData(AppData data) {
  expect(data.totalXp, 340);
  expect(data.streak, 12);
  expect(data.lastActive, '2026-12-24');
  expect(data.frozenDays, ['2026-12-10']);
  expect(data.projects['german']!.percent, 40);
  expect(data.projects['german']!.status, ProjectStatus.onTrack);
  expect(data.projects['german']!.nextAction, 'Book B1');
  expect(data.contentItems.single.status, ContentStatus.filmed);
  expect(data.weeklyReviews.single.actuals, {'german': '7'});
  expect(data.weeklyReviews.single.xpEarned, 210);
  expect(data.weekXp, {'2026-12-21': 120});
  expect(data.events.single.repeat, {0, 2});
  expect(data.goals.single.title, 'Pass ITSM');
  final exams = examsOf(data);
  expect(exams[0].studyHours, 6.5);
  expect(exams[0].date, '2027-02-16');
  expect(exams[1].done, isTrue);
  expect(exams[2].notes, 'labs');
  expect(exams[2].date, isEmpty); // last season's date is dropped
}

/// One of everything that is new since the React version. Invented values.
AppData withNewSections(AppData data) => data.copyWith(
  day: data.day.copyWith(mainTask: 'Past paper', mainTaskDone: true),
  extras: const [
    ExtraTodo(id: 1, text: 'Salon', doneOn: '2026-12-25'),
    ExtraTodo(id: 2, text: 'Going out'),
    ExtraTodo(id: 3, text: 'A long extra to-do that needs more than a line'),
  ],
  dailies: const [DailyTodo(id: 1, text: 'Read ten pages')],
  journal: const [
    JournalEntry(date: '2026-12-24', text: 'Snow.\nA quiet evening.'),
    JournalEntry(date: '2026-12-25', text: 'A walk in the morning.'),
  ],
  appearance: Appearance.dark,
  lastMode: DayMode.exam,
  workDays: const [
    WorkDay(date: '2026-12-01'),
    WorkDay(date: '2026-12-02', isHalf: true),
  ],
  skipPasses: const SkipPasses(left: 2, days: 3),
  whatIfs: const [
    WhatIf(id: 1, text: 'What if A?', settled: true),
    WhatIf(id: 2, parentId: 1, text: 'And then?'),
  ],
  money: const Money(
    loan: Loan(total: 1000, paid: 50, repaymentStart: '2030-01-01'),
    rent: 10.5,
    entries: [
      MoneyEntry(
        id: 1,
        date: '2026-12-01',
        category: 'food',
        amount: 3.2,
        place: 'Example shop',
        note: 'Bread',
      ),
    ],
    shares: [
      MoneyShare(
        id: 1,
        entryId: 1,
        person: 'Example Person',
        amount: 1.6,
        paidBack: 0.5,
      ),
    ],
  ),
  jobs: const [
    JobApplication(
      id: 1,
      company: 'Example GmbH',
      role: 'Developer',
      kind: JobKind.fullTime,
      status: JobStatus.interview,
      appliedOn: '2026-12-01',
      interviewDate: '2027-01-08',
      link: 'https://example.com',
      notes: 'Friendly',
      prepDone: {'intro'},
    ),
  ],
  unis: const [
    UniApplication(
      id: 1,
      university: 'Example Uni',
      program: 'Informatics',
      deadline: '2027-01-15',
      status: UniStatus.submitted,
      uniAssist: UniAssistStatus.inReview,
      requirements: 'English B2',
      link: 'example.com/informatics',
      notes: 'Portal',
    ),
  ],
  reminder: const Reminder(isOn: true, time: '21:15', lastShown: '2026-12-24'),
);

void main() {
  test('the new sections survive storage and a backup', () async {
    final store = MemoryStore();
    final repository = LocalAppDataRepository(store);
    final data = withNewSections(await repository.load(_today));
    await repository.save(data);
    final stored = await LocalAppDataRepository(store).load(_today);
    expect(AppDataCodec.encode(stored), AppDataCodec.encode(data));

    late String file;
    await FileBackupRepository(download: (_, text) => file = text)
        .export(data, testNow);
    final imported = await FileBackupRepository(pick: () async => file)
        .import(const AppData(day: DayLog(date: _today)));
    expect(AppDataCodec.encode(imported!), AppDataCodec.encode(data));
  });

  test('a date saved twice is one work day', () {
    final data = AppDataCodec.decode(
      jsonDecode(
        '{"workDays":[{"id":"2026-12-02","half":false},'
        '{"id":"2026-12-01"},{"id":"2026-12-02","half":true}]}',
      ) as Map<String, dynamic>,
      fallback: const AppData(day: DayLog(date: _today)),
    );
    expect(
      [for (final day in data.workDays) (day.date, day.isHalf)],
      [('2026-12-01', false), ('2026-12-02', true)],
    );
  });

  test('a file with only some sections leaves the rest alone', () async {
    final data = withNewSections(const AppData(day: DayLog(date: _today)));
    final imported = await FileBackupRepository(
      pick: () async => '{"rent": 20}',
    ).import(data);
    expect(imported!.money.rent, 20);
    expect(
      AppDataCodec.encode(imported.copyWith(money: data.money)),
      AppDataCodec.encode(data),
    );
  });

  test(
    'a file with new items adds them once and changes nothing else',
    () async {
      final data = withNewSections(const AppData(day: DayLog(date: _today)));
      final mine = data.unis.first;
      final file = jsonEncode({
        'adds': true,
        'rent': 20,
        'unis': [
          {
            'id': 1,
            'university': mine.university.toUpperCase(),
            'program': mine.program,
            'status': 'rejected',
          },
          {'id': 2, 'university': 'Uni X', 'program': 'Informatics'},
        ],
      });
      final repository = FileBackupRepository(pick: () async => file);
      final once = (await repository.import(data))!;
      expect(once.unis.last.university, 'Uni X');
      expect(
        AppDataCodec.encode(once.copyWith(unis: data.unis)),
        AppDataCodec.encode(data),
      );
      expect(once.unis.length, data.unis.length + 1);
      final twice = (await repository.import(once))!;
      expect(AppDataCodec.encode(twice), AppDataCodec.encode(once));
    },
  );

  test('an old streak is on its way to a skip pass', () async {
    final data = await LocalAppDataRepository(MemoryStore(reactStorage()))
        .load(_today);
    expect(data.skipPasses.left, 0);
    expect(data.skipPasses.days, 5); // 12 days are one week and 5 days
  });

  test('an unnamed Exam 1 becomes ITSM with its date', () async {
    final data = await LocalAppDataRepository(
      MemoryStore({
        'sri_exams':
            '{"s1":{"name":"Exam 1","date":"","studyHours":4},'
            '"s2":{"name":"My exam","date":""}}',
      }),
    ).load(_today);
    final exams = examsOf(data);
    expect(exams[0].name, 'ITSM');
    expect(exams[0].date, '2027-02-16');
    expect(exams[0].studyHours, 4);
    expect(exams[1].name, 'My exam');
    expect(exams[1].date, isEmpty);
  });

  test('a project that left the board keeps its notes', () async {
    final data = await LocalAppDataRepository(
      MemoryStore({'sri_projects': '{"automator":{"notes":"Keep this"}}'}),
    ).load(_today);
    expect(
      [for (final p in projectsOf(data)) p.info.id],
      ['sprichst', 'werkstudent', 'content', 'german'],
    );
    expect(earlierProjectsOf(data).single.progress.notes, 'Keep this');
  });

  test('progress saved by the React version opens here', () async {
    final data = await LocalAppDataRepository(MemoryStore(reactStorage()))
        .load(_today);
    _expectReactData(data);
    expect(data.day.mode, DayMode.exam);
    expect(data.day.done, {'german'});
  });

  test('saving keeps the format of the React version', () async {
    final store = MemoryStore(reactStorage());
    final repository = LocalAppDataRepository(store);
    final data = await repository.load(_today);
    await repository.save(
      data.copyWith(
        totalXp: 345,
        day: const DayLog(date: _today, mode: DayMode.free, done: {'water'}),
      ),
    );
    expect(store.values['sri_total_xp'], '345');
    expect(jsonDecode(store.values['sri_day_2026-12-25']!), {
      'mode': 'free',
      'checked': {'water': true},
    });
    // Nothing else was touched.
    final before = reactStorage()
      ..remove('sri_total_xp')
      ..remove('sri_day_2026-12-25');
    before.forEach((key, value) => expect(store.values[key], value));

    _expectReactData(
      (await LocalAppDataRepository(store).load(_today)).copyWith(totalXp: 340),
    );
  });

  test('every section survives saving and loading again', () async {
    final first = LocalAppDataRepository(MemoryStore(reactStorage()));
    final data = await first.load(_today);
    final store = MemoryStore();
    final second = LocalAppDataRepository(store);
    await second.load(_today);
    await second.save(data);
    final again = await LocalAppDataRepository(store).load(_today);
    _expectReactData(again);
    expect(again.day.done, {'german'});
  });

  test(
    'a damaged entry does not block the rest and is not overwritten',
    () async {
      final store = MemoryStore({
        ...reactStorage(),
        'sri_goals': '{oops',
        'sri_events': '[{"title":"no date"}]',
      });
      final repository = LocalAppDataRepository(store);
      final data = await repository.load(_today);
      expect(data.totalXp, 340);
      expect(data.goals, isEmpty);
      expect(data.events, isEmpty);
      await repository.save(data.copyWith(totalXp: 1));
      expect(store.values['sri_goals'], '{oops');
      expect(store.values['sri_events'], '[{"title":"no date"}]');
    },
  );

  test('clearing removes only what belongs to Sri OS', () async {
    final store = MemoryStore(reactStorage());
    await LocalAppDataRepository(store).clear();
    expect(store.values, {'other_app': 'keep me'});
  });

  group('backup', () {
    /// A file as the React version exports it.
    String reactBackup(DateTime exportedAt) {
      dynamic read(String key) => jsonDecode(reactStorage()[key]!);
      return jsonEncode({
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'version': '2.0',
        'totalXP': read('sri_total_xp'),
        'streak': read('sri_streak'),
        'lastActive': read('sri_last_active'),
        'jokerDays': read('sri_joker_days'),
        'dayData': read('sri_day_2026-12-25'),
        'projects': read('sri_projects'),
        'examSubjects': read('sri_exams'),
        'contentItems': read('sri_content'),
        'weeklyReviews': read('sri_reviews'),
        'weekXPLog': read('sri_week_xp'),
        'events': read('sri_events'),
        'goals': read('sri_goals'),
      });
    }

    const empty = AppData(day: DayLog(date: _today));
    Future<AppData?> import(String? file) =>
        FileBackupRepository(pick: () async => file).import(empty);

    test('a React backup opens here', () async {
      final data = (await import(reactBackup(testNow)))!;
      _expectReactData(data);
      expect(data.day.done, {'german'});
    });

    test("ticked habits of another day are not taken over", () async {
      final data = (await import(reactBackup(DateTime(2026, 12, 20))))!;
      _expectReactData(data);
      expect(data.day.mode, isNull);
    });

    test('export and import give the same data', () async {
      final data = (await import(reactBackup(testNow)))!;
      late String name;
      late String text;
      await FileBackupRepository(
        download: (n, t) {
          name = n;
          text = t;
        },
      ).export(data, testNow);
      expect(name, 'sri-os-backup-2026-12-25.json');
      _expectReactData((await import(text))!);
    });

    test('cancelling and wrong files change nothing', () async {
      expect(await import(null), isNull);
      expect(import('hello'), throwsFormatException);
      expect(import('[1, 2]'), throwsFormatException);
      expect(import('{"name": "other"}'), throwsFormatException);
    });
  });
}
