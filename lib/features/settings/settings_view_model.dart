import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/appearance.dart';
import '../../domain/models/reminder.dart';
import '../../domain/rules/day_rules.dart';

/// Everything the Settings page shows.
class SettingsState {
  const SettingsState({
    required this.totalXp,
    required this.streak,
    required this.reminder,
    required this.canNotify,
    required this.appearance,
  });

  final int totalXp;
  final int streak;
  final Reminder reminder;

  /// False in a browser without notifications.
  final bool canNotify;
  final Appearance appearance;
}

final settingsViewModelProvider =
    NotifierProvider.autoDispose<SettingsViewModel, SettingsState>(
      SettingsViewModel.new,
    );

class SettingsViewModel extends PageViewModel<SettingsState> {
  @override
  SettingsState stateFor(AppData data) => SettingsState(
    totalXp: data.totalXp,
    streak: data.streak,
    reminder: data.reminder,
    canNotify: ref.read(notifierProvider).isSupported,
    appearance: data.appearance,
  );

  /// Only for this device.
  void setAppearance(Appearance appearance) =>
      update((data) => data.copyWith(appearance: appearance));

  /// Turns the daily reminder on, after asking the browser, or off. Returns the
  /// message to show, or null.
  Future<String?> toggleReminder() async {
    if (data.reminder.isOn) {
      _setReminder((reminder) => reminder.copyWith(isOn: false));
      return null;
    }
    if (!await ref.read(notifierProvider).askPermission()) {
      return 'The browser blocks notifications for this page. Allow them '
          'in its settings, then try again.';
    }
    _setReminder((reminder) => reminder.copyWith(isOn: true));
    return 'Reminder on.';
  }

  /// A new time may still come today.
  void setReminderTime(String time) {
    if (time.isEmpty) return;
    _setReminder((reminder) => reminder.copyWith(time: time, lastShown: ''));
  }

  String testReminder() =>
      ref
          .read(notifierProvider)
          .show('⚡ Sri OS', 'This is how your reminder looks.')
      ? 'Sent. Nothing to see? Allow your browser in the notification '
            'settings of your Mac.'
      : 'The browser could not show it.';

  void _setReminder(Reminder Function(Reminder reminder) change) =>
      update((data) => data.copyWith(reminder: change(data.reminder)));

  /// Saves everything as a file. Returns the message to show.
  Future<String> exportBackup() async => await saveBackup()
      ? 'Backup saved to your downloads.'
      : 'The backup could not be saved.';

  /// Returns whether it worked.
  Future<bool> saveBackup() async {
    try {
      await ref
          .read(backupRepositoryProvider)
          .export(data, ref.read(clockProvider)());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Restores a backup file. Returns the message to show, or null when no file
  /// was picked.
  Future<String?> importBackup() async {
    try {
      final data = await ref.read(backupRepositoryProvider).import(this.data);
      if (data == null) return null;
      update((_) => openDay(data));
      return 'Data imported successfully!';
    } catch (_) {
      return 'Invalid backup file.';
    }
  }

  Future<void> resetEverything() =>
      ref.read(appControllerProvider.notifier).reset();
}
