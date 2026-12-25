import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app_router.dart';
import 'package:sri_os/data/local/local_app_data_repository.dart';
import 'package:sri_os/features/calendar/day_tile.dart';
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
    expect(store.values['sri_jobs'], contains('Example GmbH'));
    await openPage(tester, 'Uni');
    await type(find.byType(TextField).first, 'Example Uni');
    expect(store.values['sri_unis'], contains('Example Uni'));
  });

  testWidgets('add a plan', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Week');
    await tester.ensureVisible(find.byTooltip('Add a plan on Fri 25'));
    await tester.tap(find.byTooltip('Add a plan on Fri 25'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Call home');
    await tester.pump();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Call home'), findsNWidgets(2)); // tile and details
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('the days are square tiles that wrap with the screen', (
    tester,
  ) async {
    final plans = [
      for (var i = 0; i < 9; i++)
        '{"title":"A rather long plan number $i","date":"2026-12-25",'
            '"time":"1$i:00","repeat":[],"id":$i}',
    ];
    for (final (size, textScale, columns) in const [
      (Size(320, 640), 1.0, 2),
      (Size(390, 844), 1.6, 2),
      (Size(768, 1024), 1.0, 4),
      (Size(1440, 900), 1.0, 7),
      (Size(1920, 1080), 1.0, 7),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pumpApp(
        tester,
        store: MemoryStore({'sri_events': '[${plans.join(',')}]'}),
        size: size,
        textScale: textScale,
      );
      await openPage(tester, 'Week');
      final tiles = [
        for (var i = 0; i < 7; i++) tester.getRect(find.byType(DayTile).at(i)),
      ];
      expect(tiles.where((t) => t.top == tiles.first.top), hasLength(columns));
      expect(tiles.first.width, moreOrLessEquals(tiles.first.height));
      expect(tiles[columns - 1].right, lessThanOrEqualTo(size.width));
      expect(find.textContaining(RegExp(r'more|entries')), findsOneWidget);
    }

    // The details show what the tile has no room for.
    await tester.tapAt(tester.getCenter(find.byType(DayTile).at(4)));
    await tester.pumpAndSettle();
    expect(find.text('A rather long plan number 8'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('A rather long plan number 8'), findsNothing);
  });

  testWidgets('open an exam and log hours', (tester) async {
    final store = MemoryStore();
    await pumpApp(tester, store: store);
    await openPage(tester, 'Exams');
    await tester.tap(find.text('ITSM'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '10');
    await tester.pumpAndSettle();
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
    await openPage(tester, 'Content');
    await tester.ensureVisible(find.text('+ Add content piece'));
    await tester.tap(find.text('+ Add content piece'));
    await tester.pumpAndSettle();
    expect(find.text('New piece'), findsOneWidget);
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
