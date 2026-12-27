import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sri_os/app/app_router.dart';
import 'package:sri_os/data/local/local_app_data_repository.dart';
import 'package:sri_os/features/calendar/day_tile.dart';
import 'package:sri_os/features/calendar/upcoming_list.dart';
import 'package:sri_os/features/exams/exams_view.dart';
import 'package:sri_os/domain/models/connection.dart';
import 'package:sri_os/features/today/graph_painter.dart';
import 'package:sri_os/features/today/graph_widget.dart';
import 'package:sri_os/features/today/habits_widget.dart';
import 'package:sri_os/features/weekly/weekly_view_model.dart';

import 'saved_data_test.dart' show reactStorage, withNewSections;
import 'support/fakes.dart';

/// The React data plus one of everything new, so no page is empty.
Future<MemoryStore> _fullStorage() async {
  final store = MemoryStore(reactStorage());
  final repository = LocalAppDataRepository(store);
  await repository.save(withNewSections(await repository.load('2026-12-25')));
  return store;
}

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
    expect(find.textContaining('Pick your mode'), findsOneWidget);
    await tester.ensureVisible(find.text('Work Day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work Day'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Water'));
    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    expect(find.text('5 / 85 XP'), findsOneWidget);
    expect(store.values['sri_total_xp'], '5');
  });

  testWidgets('add, tick and delete to-dos for only today', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    final field = find.widgetWithText(TextField, 'Add for today');
    for (final text in ['Salon', 'Going out', 'Extra work']) {
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Salon'));
    await tester.tap(find.text('Salon'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Only today · 1/3 done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Only today · 1/3 done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Going out'));
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.text('Only today · 1/2 done'), findsOneWidget);
    expect(find.text('Going out'), findsNothing);
    expect(store.values['sri_day_2026-12-25'], isNot(contains('Going out')));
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
    Future<void> type(Finder field, String text) async {
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await type(find.byType(TextField).last, 'What if it snows?');
    expect(store.values['sri_what_ifs'], contains('snows'));
    await openPage(tester, 'Jobs');
    await type(find.byType(TextField).first, 'Example GmbH');
    expect(find.text('Applied on'), findsOneWidget); // its details open
    await closeSheet(tester);
    expect(store.values['sri_jobs'], contains('Example GmbH'));
    await openPage(tester, 'Uni');
    await type(find.byType(TextField).first, 'Example Uni');
    await closeSheet(tester);
    expect(store.values['sri_unis'], contains('Example Uni'));
  });

  testWidgets('add a plan', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Calendar');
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
    expect(find.text('Tomorrow'), findsOneWidget);
  });

  testWidgets('the month and the upcoming list fit the screen', (tester) async {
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
      final list = tester.getRect(find.byType(UpcomingList));
      if (size.width > 1000) {
        expect(list.left, greaterThan(last.right)); // next to the month
        expect(last.bottom, lessThanOrEqualTo(size.height));
      } else {
        expect(list.top, greaterThan(last.bottom)); // below it
      }
    }
  });

  testWidgets('a work day shows in the calendar and is counted', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 640), textScale: 1.3);
    await tester.ensureVisible(find.text('Work Day'));
    await tester.tap(find.text('Work Day'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 140 days'), findsOneWidget);

    await openPage(tester, 'Calendar');
    expect(find.bySemanticsLabel(RegExp('25 December.*, work day')), findsOne);
    await tester.tap(find.bySemanticsLabel(RegExp('Tuesday, 1 December')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Half, up to 4 h')); // a day in the past
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.textContaining('1.5 of 140'), findsOneWidget);
    expect(find.text('138.5 left'), findsOneWidget);

    await openPage(tester, 'Today');
    await tester.ensureVisible(find.text('Free Day'));
    await tester.tap(find.text('Free Day'));
    await tester.pumpAndSettle();
    expect(find.text('0.5 / 140 days'), findsOneWidget);
  });

  testWidgets('going to another page closes the sheet', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Exams');
    await tester.tap(find.text('ITSM'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsOneWidget);
    // Like the back button of the browser.
    GoRouter.of(tester.element(find.byType(ExamsView))).go('/');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsNothing);
    expect(find.byType(GraphWidget), findsOneWidget);
  });

  testWidgets('the graph is top right, and in line on a phone', (tester) async {
    for (final (size, isWide) in const [
      (Size(390, 844), false),
      (Size(1440, 900), true),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, store: await _fullStorage(), size: size);
      final graph = tester.getRect(find.byType(GraphWidget));
      final habits = tester.getRect(find.byType(HabitsWidget));
      if (isWide) {
        expect(graph.right, greaterThan(size.width - 40));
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
      await tester.ensureVisible(find.byType(GraphWidget));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(GraphWidget));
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
    await tester.tap(find.text('− Spent'));
    await tester.pumpAndSettle();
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
    await tester.tap(find.text('ITSM'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '10');
    await tester.pumpAndSettle();
    await closeSheet(tester);
    expect(find.textContaining('10h / 25h'), findsOneWidget);
    expect(store.values['sri_exams'], '{"s1":{"studyHours":10}}');
  });

  testWidgets('project details and content form fit a small phone', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 640), textScale: 1.3);
    await openPage(tester, 'Projects');
    await tester.tap(find.textContaining('Sprichst'));
    await tester.pumpAndSettle();
    expect(find.text('Next action'), findsOneWidget);
    await closeSheet(tester);
    await openPage(tester, 'Content');
    await tester.ensureVisible(find.text('+ Add content piece'));
    await tester.tap(find.text('+ Add content piece'));
    await tester.pumpAndSettle();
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
    await tester.ensureVisible(find.textContaining('Late · '));
    await tester.tap(find.textContaining('Late · '));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Done'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Call the insurance'), findsNothing);
    expect(store.values['sri_events'], contains('"done":true'));

    await openPage(tester, 'Weekly review');
    for (final question in ReviewQuestion.values) {
      expect(find.text(question.text), findsOneWidget);
      final next = find.byType(FilledButton);
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('Review done'), findsOneWidget);
    expect(store.values['sri_reviews'], contains('"gym":"1"'));
  });
}
