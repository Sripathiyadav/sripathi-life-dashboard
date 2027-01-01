import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sri_os/app/app_router.dart';
import 'package:sri_os/app/theme/app_theme.dart';
import 'package:sri_os/data/local/local_app_data_repository.dart';
import 'package:sri_os/features/calendar/day_tile.dart';
import 'package:sri_os/features/calendar/work_days_card.dart';
import 'package:sri_os/features/exams/exams_view.dart';
import 'package:sri_os/domain/models/connection.dart';
import 'package:sri_os/features/today/graph_painter.dart';
import 'package:sri_os/features/today/graph_widget.dart';
import 'package:sri_os/features/today/todo_card.dart';
import 'package:sri_os/features/weekly/weekly_view_model.dart';
import 'package:sri_os/shared/widgets/form_widgets.dart';

import 'saved_data_test.dart' show reactStorage, withNewSections;
import 'support/fakes.dart';

/// The React data plus one of everything new, so no page is empty.
Future<MemoryStore> _fullStorage() async {
  final store = MemoryStore(reactStorage());
  final repository = LocalAppDataRepository(store);
  await repository.save(withNewSections(await repository.load('2026-12-25')));
  return store;
}

Future<void> _tapPlus(WidgetTester tester, String label) async {
  final plus = find.bySemanticsLabel(label);
  await tester.ensureVisible(plus);
  await tester.pumpAndSettle();
  await tester.tap(plus);
  await tester.pumpAndSettle();
}

/// Types [text] into the sheet that the plus with [label] opens.
Future<void> _add(WidgetTester tester, String label, String text) async {
  await _tapPlus(tester, label);
  await tester.enterText(find.byType(TextField).last, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

/// A kind of day on Today with its number.
Finder _segment(String title, String value, String caption) =>
    find.bySemanticsLabel('$title\n$value\n$caption');

void main() {
  // A layout that does not fit fails the test by itself.
  for (final (size, textScale) in const [
    (Size(320, 640), 1.0),
    (Size(390, 844), 1.0),
    (Size(390, 844), 1.6),
    (Size(768, 1024), 1.0),
    (Size(1280, 800), 1.0),
    (Size(1440, 900), 1.0),
  ]) {
    testWidgets('every page fits ${size.width.round()} px at ${textScale}x', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: await _fullStorage(),
        size: size,
        textScale: textScale,
      );
      for (final page in [...mainDestinations, ...moreDestinations]) {
        await openPage(tester, page.label);
        expect(find.byWidget(page.view), findsOneWidget, reason: page.label);
      }
    });
  }

  testWidgets('pick a mode and tick a habit', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    expect(find.textContaining('Pick Work, Free or Exam'), findsOneWidget);
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Water'));
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 of \d+ done$')), findsOneWidget);
    expect(store.values['sri_total_xp'], '5');
  });

  testWidgets('add, tick and delete extra to-dos', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    for (final text in ['Salon', 'Going out', 'Extra work']) {
      await _add(tester, 'Add an extra to-do', text);
      expect(find.text(text), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Salon'));
    await tester.tap(find.text('Salon'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1 of 3 done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 of 3 done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Going out'));
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.text('Going out'), findsNothing);
    expect(store.values['sri_extras'], isNot(contains('Going out')));
  });

  testWidgets('add a to-do for every day and delete it', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    await _add(tester, 'Add a to-do', 'Read ten pages');
    await tester.tap(find.text('Read ten pages'));
    await tester.pumpAndSettle();
    expect(store.values['sri_day_2026-12-25'], contains('daily:'));
    await tester.ensureVisible(find.text('1 of 1 done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 of 1 done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Read ten pages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.text('Read ten pages'), findsNothing);
  });

  testWidgets('the main task is typed, ticked and changed', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    await tester.tap(find.text('Choose your main task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Past paper');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Past paper'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 done'), findsOneWidget);
    await tester.tap(find.text('Main task'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Past paper'), findsOneWidget);
  });

  testWidgets('write in the journal on Today and on its page', (tester) async {
    for (final size in const [Size(390, 844), Size(1440, 900)]) {
      await tester.pumpWidget(const SizedBox());
      final store = MemoryStore();
      await pumpApp(tester, store: store, size: size);
      final field = find.widgetWithText(TextField, 'Write about today...');
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Snow');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pumpAndSettle();
      final inMenu = find.widgetWithText(MenuItemButton, 'Journal');
      await tester.tap(
        inMenu.evaluate().isEmpty ? find.text('Journal').last : inMenu,
      );
      await tester.pumpAndSettle();
      expect(find.text('Snow'), findsOneWidget); // the same entry
      await tester.ensureVisible(find.text('What was hard?'));
      await tester.tap(find.text('What was hard?'));
      await tester.pumpAndSettle();
      expect(store.values['sri_journal'], contains(r'Snow\n\nWhat was hard?'));
      // The day before has its own entry.
      final previous = find.widgetWithIcon(RoundButton, Icons.chevron_left);
      await tester.ensureVisible(previous);
      await tester.pumpAndSettle();
      await tester.tap(previous);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Rain');
      await tester.pumpAndSettle();
      final next = find.widgetWithIcon(RoundButton, Icons.chevron_right);
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.textContaining('Snow'), findsOneWidget);
      expect(find.text('Rain'), findsOneWidget); // in the earlier days
      await tester.enterText(find.byType(TextField).last, 'sun');
      await tester.pumpAndSettle();
      expect(find.text('Rain'), findsNothing);
    }
  });

  testWidgets('the look follows the device until one is picked', (
    tester,
  ) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    expect(AppColors.palette, AppPalette.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(AppColors.palette, AppPalette.dark);
    await openPage(tester, 'Settings');
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(AppColors.palette, AppPalette.light);
    expect(store.values['sri_appearance'], '"light"');
    final title = tester.widget<Text>(find.text('Settings').first);
    expect(title.style!.color, AppPalette.light.text); // drawn again
  });

  testWidgets('add a company, a university, money and a what-if', (
    tester,
  ) async {
    final store = MemoryStore();
    await pumpApp(
      tester,
      store: store,
      size: const Size(320, 640),
      textScale: 1.3,
    );
    await _add(tester, 'Add a what if', 'What if it snows?');
    expect(store.values['sri_what_ifs'], contains('snows'));
    await openPage(tester, 'Jobs');
    await _add(tester, 'Add a company', 'Example GmbH');
    expect(find.text('Applied on'), findsOneWidget); // its details open
    await closeSheet(tester);
    expect(store.values['sri_jobs'], contains('Example GmbH'));
    await openPage(tester, 'Uni');
    await _add(tester, 'Add a university', 'Example Uni');
    await closeSheet(tester);
    expect(store.values['sri_unis'], contains('Example Uni'));
  });

  testWidgets('add a plan', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Calendar');
    await tester.ensureVisible(
      find.bySemanticsLabel(RegExp('Saturday, 26 December')),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('Saturday, 26 December')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add a plan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Call home');
    await tester.pump();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
    await closeSheet(tester);
    expect(find.text('Call home'), findsOneWidget); // in the upcoming list
    expect(find.text('tomorrow'), findsOneWidget);
  });

  testWidgets('the month fits the screen, with the lists next to or below it', (
    tester,
  ) async {
    for (final (size, textScale) in const [
      (Size(320, 640), 1.0),
      (Size(390, 844), 1.6),
      (Size(768, 1024), 1.0),
      (Size(1440, 900), 1.0),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpApp(
        tester,
        store: await _fullStorage(),
        size: size,
        textScale: textScale,
      );
      await openPage(tester, 'Calendar');
      final days = find.byType(DayTile);
      expect(days, findsNWidgets(35));
      final last = tester.getRect(days.last);
      expect(last.right, lessThanOrEqualTo(size.width));
      final list = tester.getRect(find.byType(WorkDaysCard));
      if (size.width > 1000) {
        expect(list.left, greaterThan(last.right)); // next to the month
      } else {
        expect(list.top, greaterThan(last.bottom)); // below it
      }
    }
  });

  testWidgets('a work day shows in the calendar and is counted', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 640), textScale: 1.3);
    await tester.ensureVisible(find.text('Work'));
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(_segment('Work', '1', 'of 140 days'), findsOneWidget);

    await openPage(tester, 'Calendar');
    expect(find.bySemanticsLabel(RegExp('25 December.*, work day')), findsOne);
    final day = find.bySemanticsLabel(RegExp('Tuesday, 1 December'));
    await tester.ensureVisible(day);
    await tester.tap(day);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Half, up to 4 h')); // a day in the past
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.textContaining('1.5 of 140'), findsOneWidget);
    expect(find.text('138.5 left'), findsOneWidget);

    await openPage(tester, 'Today');
    await tester.ensureVisible(find.text('Free'));
    await tester.tap(find.text('Free'));
    await tester.pumpAndSettle();
    expect(_segment('Work', '0.5', 'of 140 days'), findsOneWidget);
  });

  testWidgets('going to another page closes the sheet', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Exams');
    await tester.ensureVisible(find.text('ITSM'));
    await tester.tap(find.text('ITSM'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsOneWidget);
    // Like the back button of the browser.
    GoRouter.of(tester.element(find.byType(ExamsView))).go('/');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsNothing);
    expect(find.byType(GraphCard), findsOneWidget);
  });

  testWidgets('the graph is top right, and in line on a phone', (tester) async {
    for (final (size, isWide) in const [
      (Size(390, 844), false),
      (Size(1440, 900), true),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, store: await _fullStorage(), size: size);
      final graph = tester.getRect(find.byType(GraphCard));
      final habits = tester.getRect(find.byType(TodoCard));
      if (isWide) {
        expect(graph.right, greaterThan(size.width - 60));
        expect(graph.top, lessThan(120));
      } else {
        expect(graph.top, greaterThan(habits.bottom));
      }
    }
  });

  testWidgets('every point of the large graph opens its item', (tester) async {
    for (final size in const [Size(390, 844), Size(1440, 900)]) {
      await tester.pumpWidget(const SizedBox());
      final store = await _fullStorage();
      store.values['sri_goals'] =
          '[{"id":1,"title":"Read","target":9,"habitId":"german"}]';
      await pumpApp(tester, store: store, size: size);
      await tester.ensureVisible(find.byType(GraphCard));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(GraphCard));
      await tester.pumpAndSettle();
      GraphPainter painter() => tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(LargeGraph),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((paint) => paint.painter)
          .whereType<GraphPainter>()
          .single;
      final nodes = painter().graph.nodes;
      expect({for (final node in nodes) node.kind}, LifeKind.values.toSet());
      for (final node in nodes) {
        if (node.kind == LifeKind.center) continue; // opens nothing
        painter().onOpen!(node);
        await tester.pumpAndSettle();
        expect(find.byTooltip('Close'), findsNWidgets(2), reason: node.id);
        await tester.tap(find.byTooltip('Close').last);
        await tester.pumpAndSettle();
      }
      // With a finger.
      final area = find.byType(InteractiveViewer);
      final spot = GraphPainter.spotOf(
        painter().places['exam:s1']!,
        tester.getSize(area),
      );
      await tester.tapAt(tester.getTopLeft(area) + spot);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Close'), findsNWidgets(2));
    }
  });

  testWidgets('pay for a group and get the money back', (tester) async {
    await pumpApp(tester, size: const Size(320, 640), textScale: 1.3);
    await openPage(tester, 'Money');
    await _tapPlus(tester, 'Add income or spending');
    await tester.enterText(find.byType(TextField).at(0), '30');
    await tester.enterText(find.byType(TextField).at(1), 'Cafe');
    await tester.ensureVisible(find.text('I paid for a group'));
    await tester.tap(find.text('I paid for a group'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), 'Ann, Ben');
    await tester.pumpAndSettle();
    expect(find.textContaining('€10 each. Ann, Ben owe you'), findsOneWidget);
    await tester.ensureVisible(find.text('Add'));
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('by 2 people'), findsOneWidget);

    await tester.ensureVisible(find.text('by 2 people'));
    await tester.tap(find.text('by 2 people'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ann').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('All paid back'));
    await tester.tap(find.text('All paid back'));
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.text('by 1 person'), findsOneWidget);
  });

  testWidgets('open an exam and log hours', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    await openPage(tester, 'Exams');
    await tester.ensureVisible(find.text('ITSM'));
    await tester.tap(find.text('ITSM'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '10');
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.text('10 of 25h'), findsOneWidget);
    expect(store.values['sri_exams'], '{"s1":{"studyHours":10}}');
  });

  testWidgets('project details and content form fit a small phone', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 640), textScale: 1.3);
    await openPage(tester, 'Projects');
    await tester.ensureVisible(find.textContaining('Sprichst').first);
    await tester.tap(find.textContaining('Sprichst').first);
    await tester.pumpAndSettle();
    expect(find.text('Next action'), findsOneWidget);
    await closeSheet(tester);
    await openPage(tester, 'Content');
    await _tapPlus(tester, 'Add a piece');
    expect(find.text('New piece'), findsOneWidget);
    await closeSheet(tester);
  });

  testWidgets('the late card and the review fit a small phone', (tester) async {
    final store = MemoryStore({
      'sri_events':
          '[{"title":"Call the insurance about the letter",'
          '"date":"2026-12-23","time":"","repeat":[],"id":2}]',
      'sri_day_2026-12-24': '{"mode":"free","checked":{"gym":true}}',
    });
    await pumpApp(
      tester,
      store: store,
      size: const Size(320, 640),
      textScale: 1.3,
    );
    await tester.ensureVisible(find.textContaining('missed '));
    await tester.tap(find.textContaining('missed '));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Call the insurance'), findsNothing);
    expect(store.values['sri_events'], contains('"done":true'));

    await openPage(tester, 'Weekly review');
    for (final question in ReviewQuestion.values) {
      expect(find.text(question.text), findsOneWidget);
      final next = find.byType(FilledButton).last;
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('Review done'), findsOneWidget);
    expect(store.values['sri_reviews'], contains('"gym":"1"'));
  });
}
