import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app_router.dart';

import 'saved_data_test.dart' show reactStorage;
import 'support/fakes.dart';

void main() {
  // A layout that does not fit fails the test by itself.
  for (final (size, textScale) in const [
    (Size(320, 640), 1.0),
    (Size(390, 844), 1.0),
    (Size(390, 844), 1.6),
    (Size(1280, 800), 1.0),
  ]) {
    testWidgets('every page fits ${size.width.round()} px at ${textScale}x', (
      tester,
    ) async {
      await pumpApp(
        tester,
        store: MemoryStore(reactStorage()),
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
    await tester.tap(find.text('Work Day'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('2L water'));
    await tester.tap(find.text('2L water'));
    await tester.pumpAndSettle();
    expect(find.text('5 / 45 XP'), findsOneWidget);
    expect(store.values['sri_total_xp'], '5');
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
    expect(find.text('Call home'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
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
    await tester.tap(find.textContaining('Werkstudent Job'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT ACTION'), findsOneWidget);
    await openPage(tester, 'Content');
    await tester.ensureVisible(find.text('+ Add content piece'));
    await tester.tap(find.text('+ Add content piece'));
    await tester.pumpAndSettle();
    expect(find.text('NEW PIECE'), findsOneWidget);
  });
}
