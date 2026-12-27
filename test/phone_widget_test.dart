import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/data/sync/cloud_sync_repository.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/day_log.dart';
import 'package:sri_os/domain/models/day_mode.dart';
import 'package:sri_os/domain/models/extra_todo.dart';
import 'package:sri_os/domain/models/plan_event.dart';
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
      {'text': 'Salon', 'done': false},
      {'text': 'Post office', 'done': true},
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
    await tester.ensureVisible(find.text('Work Day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work Day'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Water').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water').first);
    await tester.pumpAndSettle();
    final habits = widget.summaries['secret']!['habits'] as List;
    expect(habits.where((h) => h['done'] as bool).single['label'], 'Water');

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
    expect(find.text('Set up'), findsOneWidget);
  });
}
