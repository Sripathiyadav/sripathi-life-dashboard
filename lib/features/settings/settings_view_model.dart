import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/rules/day_rules.dart';

/// Everything the Settings page shows.
class SettingsState {
  const SettingsState({required this.totalXp, required this.streak});

  final int totalXp;
  final int streak;
}

final settingsViewModelProvider =
    NotifierProvider.autoDispose<SettingsViewModel, SettingsState>(
      SettingsViewModel.new,
    );

class SettingsViewModel extends PageViewModel<SettingsState> {
  @override
  SettingsState stateFor(AppData data) =>
      SettingsState(totalXp: data.totalXp, streak: data.streak);

  /// Saves everything as a file. Returns the message to show.
  Future<String> exportBackup() async {
    try {
      await ref
          .read(backupRepositoryProvider)
          .export(data, ref.read(clockProvider)());
      return '✅ Backup saved to your downloads.';
    } catch (_) {
      return '❌ The backup could not be saved.';
    }
  }

  /// Restores a backup file. Returns the message to show, or null when no file
  /// was picked.
  Future<String?> importBackup() async {
    try {
      final data = await ref.read(backupRepositoryProvider).import(this.data);
      if (data == null) return null;
      update((_) => openDay(data));
      return '✅ Data imported successfully!';
    } catch (_) {
      return '❌ Invalid backup file.';
    }
  }

  Future<void> resetEverything() =>
      ref.read(appControllerProvider.notifier).reset();
}
