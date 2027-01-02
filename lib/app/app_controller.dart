import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup/file_backup_repository.dart';
import '../data/notifications/browser_notifier.dart';
import '../domain/models/app_data.dart';
import '../domain/models/phone_event.dart';
import '../domain/models/widget_tick.dart';
import '../domain/repositories/app_data_repository.dart';
import '../domain/repositories/backup_repository.dart';
import '../domain/repositories/notifier.dart' as domain;
import '../domain/rules/dates.dart';
import '../domain/rules/day_rules.dart';
import '../domain/rules/phone_calendar_rules.dart';
import '../domain/rules/phone_widget_rules.dart';
import '../domain/rules/reminder_rules.dart';
import '../domain/rules/streak_rules.dart';

/// The device's clock. Tests replace it with a fixed time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Set in `main.dart`, and by the tests.
final appDataRepositoryProvider = Provider<AppDataRepository>(
  (ref) => throw UnimplementedError('Set in main.dart'),
);

/// What was saved when the app opened. Set in `main.dart`, and by the tests.
final savedDataProvider = Provider<AppData>(
  (ref) => throw UnimplementedError('Set in main.dart'),
);

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => const FileBackupRepository(),
);

final notifierProvider = Provider<domain.Notifier>(
  (ref) => const BrowserNotifier(),
);

final appControllerProvider = NotifierProvider<AppController, AppData>(
  AppController.new,
);

/// The one place that holds the app's data and saves it.
///
/// Every view model reads from here and changes data through [update], so all
/// pages always show the same numbers.
class AppController extends Notifier<AppData> {
  @override
  AppData build() => openDay(ref.read(savedDataProvider));

  AppDataRepository get _repository => ref.read(appDataRepositoryProvider);

  /// Applies [change] and saves the result.
  void update(AppData Function(AppData data) change) {
    final next = change(state);
    _repository.save(next); // first, because syncing reads what is saved
    state = next;
  }

  /// Starts a new day when the date has changed while the app was open.
  Future<void> refreshDay() async {
    final today = dateKey(ref.read(clockProvider)());
    if (today == state.today) return;
    state = openDay(await _repository.load(today));
  }

  /// Shows what another device changed, once it is saved on this one.
  Future<void> reload() async {
    final saved = await _repository.load(state.today);
    final days = await _repository.loadDays(daysSinceLastActive(saved));
    final next = continueStreak(saved, days);
    if (!identical(next, saved)) await _repository.save(next);
    state = openDay(next);
  }

  /// Ticks off what was tapped on the widget. The app may not have been open
  /// on that day, so each tick is saved for its own day.
  Future<void> tickFromWidget(List<WidgetTick> ticks) async {
    await refreshDay();
    final byDate = [...ticks]..sort((a, b) => a.date.compareTo(b.date));
    for (final tick in byDate) {
      if (tick.date.compareTo(state.today) >= 0) {
        update((data) => tickTodo(data, tick.todo));
        continue;
      }
      final day = openDay(await _repository.load(tick.date));
      await _repository.save(tickTodo(day, tick.todo));
      state = openDay(await _repository.load(state.today));
    }
  }

  /// Changes the plans that were changed in the calendar of the iPhone.
  Future<void> changePlansFromPhone(List<PhonePlanChange> changes) async {
    for (final change in changes) {
      update((data) => changePlanFromPhone(data, change));
    }
  }

  Future<void> showPhoneEvents(List<PhoneEvent> events) async {
    if (events.isEmpty && state.phoneEvents.isEmpty) return;
    update((data) => data.copyWith(phoneEvents: events));
  }

  /// Shows the daily reminder once its time has come.
  void remind() {
    final text = dueReminder(state, ref.read(clockProvider)());
    if (text == null) return;
    if (!ref.read(notifierProvider).show('⚡ Sri OS', text)) return;
    update(
      (data) => data.copyWith(
        reminder: data.reminder.copyWith(lastShown: data.today),
      ),
    );
  }

  /// Deletes everything and starts again.
  Future<void> reset() async {
    await _repository.clear();
    state = await _repository.load(state.today);
  }
}

/// Ids for new items: the time in milliseconds, as in the React version.
int newId(Ref ref) => ref.read(clockProvider)().millisecondsSinceEpoch;
