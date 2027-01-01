import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sri_os/app/app_controller.dart';
import 'package:sri_os/app/sync_controller.dart';
import 'package:sri_os/data/sync/cloud_sync_repository.dart';
import 'package:sri_os/data/sync/device_records.dart';
import 'package:sri_os/data/sync/json_merge.dart';
import 'package:sri_os/domain/catalogue/habits.dart';
import 'package:sri_os/domain/models/app_data.dart';
import 'package:sri_os/domain/models/plan_event.dart';
import 'package:sri_os/domain/models/project.dart';
import 'package:sri_os/domain/models/sync_state.dart';
import 'package:sri_os/domain/rules/day_rules.dart';
import 'package:sri_os/domain/rules/work_day_rules.dart';
import 'package:sri_os/features/money/money_view_model.dart';

import 'saved_data_test.dart' show reactStorage, withNewSections;
import 'support/fake_cloud.dart';
import 'support/fakes.dart';

/// A device with the whole app, but without a screen.
class _Device {
  _Device(this.store, this.cloud, this.clock, this.container);

  static Future<_Device> open(
    FakeAccount account, {
    Map<String, String>? saved,
    MemoryStore? store,
    DateTime? now,
  }) async {
    final storage = store ?? MemoryStore(saved);
    final cloud = FakeCloud(account);
    final clock = FakeClock(now ?? testNow);
    final sync = CloudSyncRepository(
      store: storage,
      cloud: cloud,
      clock: clock.call,
      saveDelay: Duration.zero,
    );
    addTearDown(sync.dispose);
    final container = await testContainer(
      store: storage,
      clock: clock,
      sync: sync,
    );
    container.listen(syncControllerProvider, (_, _) {});
    final device = _Device(storage, cloud, clock, container);
    await settle();
    await container.read(syncControllerProvider.notifier).signIn();
    await settle();
    return device;
  }

  final MemoryStore store;
  final FakeCloud cloud;
  final FakeClock clock;
  final ProviderContainer container;

  AppData get data => container.read(appControllerProvider);
  SyncState get sync => container.read(syncControllerProvider);
  SyncController get controller =>
      container.read(syncControllerProvider.notifier);

  void change(AppData Function(AppData data) change) =>
      container.read(appControllerProvider.notifier).update(change);
  void tick(String habitId) => change(
    (data) => toggleHabit(data, habits.firstWhere((h) => h.id == habitId)),
  );
  void plan(int id, String title) => change(
    (data) => data.copyWith(
      events: [
        ...data.events,
        PlanEvent(id: id, title: title, date: '2026-12-28'),
      ],
    ),
  );

  Future<void> goOnline() async {
    cloud.isOnline = true;
    controller.retry();
    await settle();
  }
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

int xpOf(String id) => habits.firstWhere((h) => h.id == id).xp;

void main() {
  final (first, second) = ('itsm', 'protein');

  test('the same work day on two devices counts once', () async {
    final account = FakeAccount();
    final mac = await _Device.open(account, saved: reactStorage());
    final phone = await _Device.open(account);
    mac.cloud.isOnline = phone.cloud.isOnline = false;
    mac.change((data) => markWorkDay(data, '2026-12-25'));
    phone.clock.now = phone.clock.now.add(const Duration(minutes: 1));
    phone.change((data) => markWorkDay(data, '2026-12-25', isHalf: true));
    await settle();
    await mac.goOnline();
    await phone.goOnline();
    await settle();
    for (final device in [mac, phone]) {
      expect(WorkYear(2026, device.data.workDays).used, 0.5); // the newer one
    }
  });

  group('joining', () {
    test(
      'the first device brings its progress, the next one gets it',
      () async {
        final account = FakeAccount();
        final mac = await _Device.open(account, saved: reactStorage());
        expect(mac.sync.status, SyncStatus.synced);

        final phone = await _Device.open(account);
        expect(phone.sync.status, SyncStatus.synced);
        expect(phone.data.totalXp, 340);
        expect(phone.data.streak, 13); // today's tick was not counted yet
        expect(phone.data.day.done, {'german'});
        expect(phone.data.projects['german']!.nextAction, 'Book B1');
        expect(phone.data.events.single.title, 'Shift');
        expect(phone.store.values['sri_day_2026-12-24'], isNotNull);
        expect(phone.store.values, isNot(contains('other_app')));
        expect(mac.store.values['other_app'], 'keep me');
      },
    );

    test('every section arrives', () async {
      final store = MemoryStore(reactStorage());
      final source = await testContainer(store: store);
      source.read(appControllerProvider.notifier).update(withNewSections);
      final account = FakeAccount();
      await _Device.open(account, store: store);
      final phone = await _Device.open(account);
      const onlyHere = {'sri_reminder', 'sri_appearance'};
      for (final MapEntry(:key, :value) in phone.store.values.entries) {
        if (key.startsWith('sri_')) {
          expect(value, isNotEmpty);
        }
      }
      expect(
        phone.store.values.keys.where((k) => k.startsWith('sri_')).toSet(),
        store.values.keys
            .where((k) => k.startsWith('sri_') && !onlyHere.contains(k))
            .toSet(),
      );
      // These stay on their own device.
      expect(store.values.keys, containsAll(onlyHere));
    });

    for (final keep in [true, false]) {
      test('two devices with progress: keepThisDevice $keep', () async {
        final account = FakeAccount();
        final mac = await _Device.open(account, saved: reactStorage());
        final phone = await _Device.open(
          account,
          saved: {
            'sri_total_xp': '50',
            'sri_events':
                '[{"id":9,"title":"Mine","date":"2026-12-29",'
                '"time":"","repeat":[]}]',
          },
        );
        expect(phone.sync.status, SyncStatus.needsChoice);
        expect(phone.sync.here!.totalXp, 50);
        expect(phone.sync.account!.totalXp, 340);
        expect(
          account.values['totalXP'],
          340,
        ); // nothing sent before the choice

        await phone.controller.choose(keepThisDevice: keep);
        await settle();
        for (final device in [mac, phone]) {
          expect(device.data.totalXp, keep ? 50 : 340);
          expect(device.data.events.single.title, keep ? 'Mine' : 'Shift');
          expect(device.data.projects.isEmpty, keep);
        }
      });
    }
  });

  group('two devices', () {
    late FakeAccount account;
    late _Device mac;
    late _Device phone;

    setUp(() async {
      account = FakeAccount();
      mac = await _Device.open(account, saved: reactStorage());
      phone = await _Device.open(account);
    });

    test('a change shows up on the other one', () async {
      mac.plan(100, 'Dentist');
      await settle();
      expect(phone.data.events.map((e) => e.title), ['Shift', 'Dentist']);
      phone.change((data) => data.copyWith(events: const []));
      await settle();
      expect(mac.data.events, isEmpty);
    });

    test('changes without internet are joined', () async {
      phone.cloud.isOnline = false;
      phone
        ..tick(first)
        ..plan(100, 'From the phone');
      await settle();
      expect(phone.sync.status, SyncStatus.offline);
      mac
        ..tick(second)
        ..plan(101, 'From the Mac');
      await settle();
      await phone.goOnline();
      for (final device in [mac, phone]) {
        expect(device.sync.status, SyncStatus.synced);
        expect(device.data.totalXp, 340 + xpOf(first) + xpOf(second));
        expect(device.data.day.done, {'german', first, second});
        expect(
          device.data.events.map((e) => e.title),
          containsAll(['Shift', 'From the phone', 'From the Mac']),
        );
        expect(device.data.streak, 13);
      }
    });

    test('extra to-dos from both devices are kept', () async {
      void add(_Device device, int id, String text) =>
          device.change((data) => addExtra(data, id: id, text: text));
      add(mac, 1, 'Salon');
      await settle();
      phone.cloud.isOnline = false;
      phone.change((data) => toggleExtra(data, 1));
      add(phone, 3, 'Going out');
      add(mac, 2, 'Extra work');
      await settle();
      await phone.goOnline();
      for (final device in [mac, phone]) {
        expect(
          [for (final e in device.data.extras) (e.text, e.isDone)],
          [('Salon', true), ('Extra work', false), ('Going out', false)],
        );
      }
      mac.change((data) => deleteExtra(data, 1));
      await settle();
      expect(phone.data.extras, hasLength(2));
    });

    test('an extra to-do ticked without internet counts its day', () async {
      mac.change((data) => addExtra(data, id: 1, text: 'Salon'));
      await settle();
      final streak = mac.data.streak;
      phone.cloud.isOnline = false;
      phone.change((data) => toggleExtra(data, 1));
      await settle();
      await phone.goOnline();
      expect(mac.data.extras.single.doneOn, '2026-12-25');
      expect(mac.data.streak, phone.data.streak);
      expect(mac.data.streak, greaterThanOrEqualTo(streak));
    });

    test('a deleted group payment is gone on the other one', () async {
      mac.change(withNewSections);
      await settle();
      expect(phone.data.money.shares.single.paidBack, 0.5);
      final money = phone.container.listen(moneyViewModelProvider, (_, _) {});
      phone.container
          .read(moneyViewModelProvider.notifier)
          .deleteEntry(money.read().money.entries.single);
      await settle();
      expect(mac.data.money.entries, isEmpty);
      expect(mac.data.money.shares, isEmpty);
    });

    test('the newer edit of the same field wins', () async {
      void setAction(_Device device, String text) => device.change(
        (data) => data.copyWith(
          projects: {
            'german': (data.projects['german'] ?? const ProjectProgress())
                .copyWith(nextAction: text),
          },
        ),
      );
      phone.cloud.isOnline = false;
      setAction(phone, 'older');
      mac.clock.now = testNow.add(const Duration(minutes: 5));
      setAction(mac, 'newer');
      await settle();
      phone.clock.now = testNow.add(const Duration(hours: 1));
      phone.tick(first); // must not make the old edit look new
      await phone.goOnline();
      expect(mac.data.projects['german']!.nextAction, 'newer');
      expect(phone.data.projects['german']!.nextAction, 'newer');
    });

    test('a phone left alone for days does not cost the streak', () async {
      final days = [for (var i = 0; i < 8; i++) testNow.add(Duration(days: i))];
      phone.cloud.isOnline = false;
      for (final day in days) {
        mac.clock.now = day;
        await mac.container.read(appControllerProvider.notifier).refreshDay();
        mac.tick(first);
        await settle();
      }
      expect(mac.data.streak, 20);
      final last = days.last.add(const Duration(days: 1));
      for (final device in [mac, phone]) {
        device.clock.now = last;
        await device.container
            .read(appControllerProvider.notifier)
            .refreshDay();
      }
      phone.tick(second); // before it knows about the Mac's days
      await phone.goOnline();
      expect(phone.data.streak, 21);
      expect(mac.data.streak, 21);
      expect(mac.data.frozenDays, phone.data.frozenDays);
      expect(mac.data.lastActive, '2027-01-02');
    });

    test('reopening continues where it stopped', () async {
      mac.cloud.isOnline = false;
      mac.plan(100, 'Offline');
      final again = await _Device.open(account, store: mac.store);
      expect(again.sync.status, SyncStatus.synced);
      expect(phone.data.events.last.title, 'Offline');
      expect(phone.data.totalXp, 340);
    });

    test('damaged data here is not deleted there', () async {
      mac.store.values['sri_events'] = '[{"id":';
      mac.tick(first);
      await settle();
      expect(phone.data.events.single.title, 'Shift');
    });

    test('any mix of changes ends the same on both', () async {
      final random = Random(1);
      var id = 1000;
      for (var round = 0; round < 60; round++) {
        final device = random.nextBool() ? mac : phone;
        device.clock.now = device.clock.now.add(const Duration(seconds: 1));
        switch (random.nextInt(5)) {
          case 0:
            device.tick(random.nextBool() ? first : second);
          case 1:
            device.plan(id++, 'Plan');
          case 2:
            device.change(
              (data) => data.copyWith(events: data.events.skip(1).toList()),
            );
          case 3:
            device.cloud.isOnline = false;
          case 4:
            device.cloud.isOnline = true;
            device.controller.retry();
        }
        if (random.nextBool()) await settle();
      }
      await phone.goOnline();
      await mac.goOnline();
      await settle();
      final records = [
        for (final device in [mac, phone])
          DeviceRecords(device.store).read(const {}),
      ];
      expect(jsonEquals(records[0], records[1]), isTrue);
      expect(jsonEquals(records[0], account.values), isTrue);
    });

    test('reset clears both', () async {
      await mac.container.read(appControllerProvider.notifier).reset();
      await settle();
      expect(phone.data.totalXp, 0);
      expect(phone.data.events, isEmpty);
      expect(account.values, isEmpty);
    });

    test('after signing out nothing is shared', () async {
      await phone.controller.signOut();
      await settle();
      expect(phone.sync.status, SyncStatus.signedOut);
      phone.plan(100, 'Private');
      await settle();
      expect(mac.data.events.length, 1);
      expect(phone.data.events.length, 2);
    });
  });

  test('new items keep the order of the list', () {
    final store = MemoryStore({
      'sri_jobs': '[{"id":30},{"id":20}]',
      'sri_goals': '[{"id":20},{"id":30}]',
    });
    DeviceRecords(store).write({
      'jobs:40': {'id': 40},
      'jobs:20': null,
      'goals:40': {'id': 40},
    }, const {});
    expect(store.values['sri_jobs'], '[{"id":40},{"id":30}]');
    expect(store.values['sri_goals'], '[{"id":20},{"id":30},{"id":40}]');
  });

  test('an edit beats a deletion', () {
    dynamic merge(dynamic mine, dynamic theirs) => mergeJson(
      path: 'jobs:1',
      base: {'a': 1},
      mine: mine,
      theirs: theirs,
      mineIsNewer: true,
    );
    expect(merge(null, {'a': 2}), {'a': 2});
    expect(merge({'a': 2}, null), {'a': 2});
    expect(merge(null, {'a': 1}), isNull);
  });

  testWidgets('sign in and choose on the Settings page', (tester) async {
    final account = FakeAccount();
    CloudSyncRepository open(MemoryStore store) => CloudSyncRepository(
      store: store,
      cloud: FakeCloud(account),
      saveDelay: Duration.zero,
    );
    // Another device was here before.
    final other = open(MemoryStore(reactStorage()));
    await other.start();
    await tester.pump();
    await other.signIn();
    await tester.pump(const Duration(milliseconds: 50));
    expect(account.values['totalXP'], 340);

    final store = MemoryStore({'sri_total_xp': '50'});
    await pumpApp(tester, store: store, sync: open(store));
    // Today says so too, until this device is in sync.
    expect(find.textContaining('not syncing'), findsOneWidget);
    await openPage(tester, 'Settings');
    await tester.ensureVisible(find.text('Sign in with Google'));
    await tester.tap(find.text('Sign in with Google'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Choose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    expect(find.text('50 XP'), findsOneWidget);
    expect(find.text('340 XP'), findsOneWidget);
    await tester.ensureVisible(find.text('Keep this').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep this').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    expect(account.values['totalXP'], 50);
    expect(find.textContaining('Up to date'), findsOneWidget);
  });
}
