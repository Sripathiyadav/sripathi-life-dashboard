import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app_controller.dart';
import 'package:sri_os/data/sync/cloud_sync_repository.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/day_log.dart';
import 'package:sri_os/domain/models/day_mode.dart';
import 'package:sri_os/domain/models/extra_todo.dart';
import 'package:sri_os/domain/models/phone_event.dart';
import 'package:sri_os/domain/models/plan_event.dart';
import 'package:sri_os/domain/models/widget_tick.dart';
import 'package:sri_os/domain/rules/phone_calendar_rules.dart';
import 'package:sri_os/domain/rules/phone_widget_rules.dart';

import 'saved_data_test.dart' show withNewSections;
import 'support/fake_cloud.dart';
import 'support/fakes.dart';

void main() {
  test('the summary has the day and the next plans', () {
    final summary = phoneWidgetSummaryOf(
      const AppData(
        day: DayLog(
          date: '2026-12-25',
          mode: DayMode.work,
          done: {'water'},
          mainTask: 'Past paper',
        ),
        streak: 4,
        extras: [
          ExtraTodo(id: 1, text: 'Salon'),
          ExtraTodo(id: 2, text: 'Post office', doneOn: '2026-12-25'),
          ExtraTodo(id: 3, text: 'Old one', doneOn: '2026-12-24'),
        ],
        events: [
          PlanEvent(
            id: 1,
            title: 'Class',
            date: '2026-12-21',
            time: '18:00',
            repeat: {0},
          ),
          PlanEvent(id: 2, title: 'Party', date: '2026-12-31'),
          PlanEvent(id: 3, title: 'Later', date: '2027-03-01'),
        ],
      ),
    );
    expect(summary['streak'], 4);
    expect(summary['mainTask'], {'text': 'Past paper', 'done': false});
    expect(summary['extras'], [
      {'id': 'extra:1', 'text': 'Salon', 'done': false},
      {'id': 'extra:2', 'text': 'Post office', 'done': true},
    ]);
    final habits = summary['habits'] as List;
    expect(habits.where((h) => h['done'] as bool).single['label'], 'Water');
    expect(habits.any((h) => h['label'] == 'Post content'), isFalse);
    expect(
      [for (final p in summary['plans'] as List) '${p['date']} ${p['title']}'],
      ['2026-12-28 Class', '2026-12-31 Party', '2027-01-04 Class'],
    );
  });

  test('money, jobs and universities stay out of the summary', () {
    final text = phoneWidgetSummaryOf(
      withNewSections(const AppData(day: DayLog(date: '2026-12-25'))),
    ).toString();
    for (final secret in ['Example', '1000', 'Bread', 'loan', 'What if']) {
      expect(text, isNot(contains(secret)));
    }
  });

  test('a tap on the widget counts for the day it was made', () async {
    final store = MemoryStore({
      'sri_streak': '4',
      'sri_last_active': '"2026-12-23"',
      'sri_extras': '[{"id":1,"text":"Salon","doneOn":""}]',
      'sri_day_2026-12-24': '{"mainTask":"Past paper"}',
    });
    final container = await testContainer(store: store);
    final app = container.read(appControllerProvider.notifier);
    const ticks = [
      WidgetTick(todo: 'habit:water', date: '2026-12-25'),
      WidgetTick(todo: 'habit:skin', date: '2026-12-24'),
      WidgetTick(todo: 'main', date: '2026-12-24'),
      WidgetTick(todo: 'extra:1', date: '2026-12-24'),
      WidgetTick(todo: 'extra:99', date: '2026-12-24'),
    ];
    await app.tickFromWidget(ticks);
    await app.tickFromWidget(ticks); // twice changes nothing
    expect(store.values['sri_day_2026-12-24'], contains('skin'));
    expect(store.values['sri_day_2026-12-25'], isNot(contains('skin')));
    expect(store.values['sri_extras'], contains('2026-12-24'));
    expect(store.values['sri_total_xp'], '10');
    expect(store.values['sri_streak'], '6');
    expect(container.read(appControllerProvider).day.done, {'water'});
  });

  test('a late tap leaves a streak that already goes on alone', () {
    const data = AppData(
      day: DayLog(date: '2026-12-24'),
      streak: 9,
      lastActive: '2026-12-25',
    );
    final next = tickTodo(data, 'habit:water');
    expect((next.streak, next.lastActive, next.totalXp), (9, '2026-12-25', 5));
  });

  test('the calendar on the iPhone gets every day of a plan', () {
    const data = AppData(
      day: DayLog(date: '2026-12-25'),
      events: [
        PlanEvent(id: 1, title: 'Class', date: '2026-12-21', repeat: {0}),
        PlanEvent(id: 2, title: 'Party', date: '2026-12-31', time: '20:00'),
        PlanEvent(id: 3, title: 'Over', date: '2026-12-24'),
      ],
    );
    final entries = phoneCalendarOf(data);
    expect(
      [for (final e in entries.take(3)) '${e['id']} ${e['date']} ${e['time']}'],
      [
        '1@2026-12-28 2026-12-28 ',
        '2 2026-12-31 20:00',
        '1@2027-01-04 2027-01-04 ',
      ],
    );
    expect(entries.where((e) => '${e['id']}'.startsWith('exam:')), isNotEmpty);
    expect(entries.where((e) => e['title'] == 'Class'), hasLength(9));
    expect(entries.where((e) => e['title'] == 'Over'), isEmpty);
  });

  test('a plan changed on the iPhone changes here, a repeating one not', () {
    const data = AppData(
      day: DayLog(date: '2026-12-25'),
      events: [
        PlanEvent(id: 1, title: 'Class', date: '2026-12-21', repeat: {0}),
        PlanEvent(id: 2, title: 'Party', date: '2026-12-31', done: true),
      ],
    );
    AppData change(int id, [String title = '']) => changePlanFromPhone(
      data,
      PhonePlanChange(planId: id, title: title, date: '2027-01-02'),
    );
    expect(change(1).events, hasLength(2));
    expect(change(2).events.single.id, 1);
    final moved = change(2, 'Big party').events.last;
    expect(
      (moved.title, moved.date, moved.done),
      ('Big party', '2027-01-02', false),
    );
    expect(change(9, 'Gone').events, hasLength(2));
  });

  testWidgets('set it up, tick a habit, and turn it off', (tester) async {
    final store = MemoryStore();
    final widget = FakePhoneWidget();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpApp(
      tester,
      store: store,
      phoneWidget: widget,
      sync: CloudSyncRepository(
        store: store,
        cloud: FakeCloud(FakeAccount()),
        saveDelay: Duration.zero,
      ),
    );
    await openPage(tester, 'Settings');
    await tester.tap(find.text('Sign in with Google'));
    await tester.pumpAndSettle();
    expect(widget.summaries, isEmpty); // nothing is shared before it is set up

    await tester.ensureVisible(find.text('Set up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up'));
    await tester.pumpAndSettle();
    expect(widget.summaries.keys, ['secret']);
    await tester.tap(find.text('Copy the script'));
    expect(copied, contains('/documents/widgets/secret"'));
    await closeSheet(tester);

    await openPage(tester, 'Today');
    await tester.ensureVisible(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Water').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water').first);
    await tester.pumpAndSettle();
    final habits = widget.summaries['secret']!['habits'] as List;
    expect(habits.where((h) => h['done'] as bool).single['label'], 'Water');

    widget.taps.add([
      const WidgetTick(todo: 'habit:skin', date: '2026-12-25'),
      const WidgetTick(todo: 'habit:water', date: '2026-12-25'), // done already
    ]);
    await tester.pumpAndSettle();
    expect(store.values['sri_total_xp'], '10');
    expect(
      (widget.summaries['secret']!['habits'] as List)
          .where((h) => h['done'] as bool)
          .map((h) => h['label']),
      ['Water', 'Skin routine'],
    );

    // The calendar of the iPhone: one day, and one over two days.
    widget.calendar.add(const [
      PhoneEvent(title: 'Dentist', date: '2026-12-25', time: '09:00'),
      PhoneEvent(title: 'Trip', date: '2026-12-27', until: '2026-12-28'),
    ]);
    await tester.pumpAndSettle();
    expect(store.values['sri_phone_events'], contains('Dentist'));
    await openPage(tester, 'Calendar');
    expect(find.textContaining('Dentist'), findsWidgets);
    expect(widget.summaries.toString(), isNot(contains('Dentist')));

    await openPage(tester, 'Settings');
    await tester.ensureVisible(find.text('Show the steps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show the steps'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Turn off'));
    await tester.tap(find.text('Turn off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn off').last);
    await tester.pumpAndSettle();
    expect(widget.summaries, isEmpty);
    expect(store.values['sri_phone_events'], '[]');
    expect(find.text('Set up'), findsOneWidget);
  });
}
