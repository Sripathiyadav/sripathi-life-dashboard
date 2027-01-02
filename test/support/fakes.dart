import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app.dart';
import 'package:sri_os/app/app_controller.dart';
import 'package:sri_os/app/phone_widget_controller.dart';
import 'package:sri_os/app/sync_controller.dart';
import 'package:sri_os/data/local/key_value_store.dart';
import 'package:sri_os/data/local/local_app_data_repository.dart';
import 'package:sri_os/data/sync/cloud_sync_repository.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/phone_event.dart';
import 'package:sri_os/domain/models/widget_tick.dart';
import 'package:sri_os/domain/repositories/backup_repository.dart';
import 'package:sri_os/domain/repositories/notifier.dart' as domain;
import 'package:sri_os/domain/repositories/phone_widget_repository.dart';
import 'package:sri_os/domain/repositories/sync_repository.dart';
import 'package:sri_os/domain/rules/dates.dart';

/// Storage that only lives as long as the test.
class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;

  @override
  Iterable<String> get keys => values.keys;
  @override
  String? read(String key) => values[key];
  @override
  void write(String key, String value) => values[key] = value;
  @override
  void remove(String key) => values.remove(key);
}

/// A clock the test can move.
class FakeClock {
  FakeClock(this.now);

  DateTime now;
  DateTime call() => now;
}

/// Remembers the messages instead of showing them.
class FakeNotifier implements domain.Notifier {
  bool isAllowed = true;
  final shown = <String>[];

  @override
  bool get isSupported => true;
  @override
  Future<bool> askPermission() async => isAllowed;
  @override
  bool show(String title, String text) {
    shown.add(text);
    return true;
  }
}

class FakePhoneWidget implements PhoneWidgetRepository {
  String? key;

  /// By key, like in the cloud.
  final summaries = <String, Map<String, dynamic>>{};

  /// What was tapped before the app opened, and what is tapped now.
  var waiting = <WidgetTick>[];
  final taps = StreamController<List<WidgetTick>>.broadcast();

  @override
  Stream<List<WidgetTick>> ticks(String key) async* {
    yield waiting;
    yield* taps.stream;
  }

  final changedPlans = StreamController<List<PhonePlanChange>>.broadcast();
  final calendar = StreamController<List<PhoneEvent>>.broadcast();

  @override
  Stream<List<PhonePlanChange>> planChanges(String key) async* {
    yield const [];
    yield* changedPlans.stream;
  }

  @override
  Stream<List<PhoneEvent>> phoneEvents(String key) async* {
    yield const [];
    yield* calendar.stream;
  }

  @override
  Future<String?> loadKey() async => key;
  @override
  Future<String> createKey() async => key = 'secret';
  @override
  Future<void> publish(String key, Map<String, dynamic> summary) async =>
      summaries[key] = summary;
  @override
  Future<void> delete(String key) async {
    summaries.remove(key);
    this.key = null;
  }
}

/// Friday, 25 December 2026, 10:00.
final testNow = DateTime(2026, 12, 25, 10);

Future<List<Override>> testOverrides({
  MemoryStore? store,
  FakeClock? clock,
  BackupRepository? backup,
  domain.Notifier? notifier,
  SyncRepository? sync,
  PhoneWidgetRepository? phoneWidget,
}) async {
  final time = clock ?? FakeClock(testNow);
  final storage = store ?? MemoryStore();
  final repository = LocalAppDataRepository(storage);
  final AppData saved = await repository.load(dateKey(time.now));
  return [
    appDataRepositoryProvider.overrideWithValue(repository),
    savedDataProvider.overrideWithValue(saved),
    clockProvider.overrideWithValue(time.call),
    if (backup != null) backupRepositoryProvider.overrideWithValue(backup),
    notifierProvider.overrideWithValue(notifier ?? FakeNotifier()),
    syncRepositoryProvider.overrideWithValue(
      sync ?? CloudSyncRepository(store: storage, cloud: null),
    ),
    phoneWidgetRepositoryProvider.overrideWithValue(
      phoneWidget ?? FakePhoneWidget(),
    ),
  ];
}

/// View models without any screen.
Future<ProviderContainer> testContainer({
  MemoryStore? store,
  FakeClock? clock,
  BackupRepository? backup,
  domain.Notifier? notifier,
  SyncRepository? sync,
}) async {
  final container = ProviderContainer(
    overrides: await testOverrides(
      store: store,
      clock: clock,
      backup: backup,
      notifier: notifier,
      sync: sync,
    ),
  );
  addTearDown(container.dispose);
  return container;
}

/// The whole app on a phone-sized screen.
Future<void> pumpApp(
  WidgetTester tester, {
  MemoryStore? store,
  Size size = const Size(390, 844),
  double textScale = 1,
  SyncRepository? sync,
  PhoneWidgetRepository? phoneWidget,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  // The globe would keep turning, and the test would wait for it.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: await testOverrides(
        store: store,
        sync: sync,
        phoneWidget: phoneWidget,
      ),
      child: const SriOsApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens a page through the bar at the bottom.
Future<void> openPage(WidgetTester tester, String label) async {
  final tab = find.bySemanticsLabel(label);
  if (tab.evaluate().isEmpty) {
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(label).last);
  } else {
    await tester.tap(tab.last);
  }
  await tester.pumpAndSettle();
}

/// Closes what a tap on a widget opened.
Future<void> closeSheet(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Close'));
  await tester.pumpAndSettle();
}
