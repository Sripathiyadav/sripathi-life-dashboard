import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup/file_backup_repository.dart';
import '../domain/models/app_data.dart';
import '../domain/repositories/app_data_repository.dart';
import '../domain/repositories/backup_repository.dart';
import '../domain/rules/dates.dart';
import '../domain/rules/day_rules.dart';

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
    state = change(state);
    _repository.save(state);
  }

  /// Starts a new day when the date has changed while the app was open.
  Future<void> refreshDay() async {
    final today = dateKey(ref.read(clockProvider)());
    if (today == state.today) return;
    state = openDay(await _repository.load(today));
  }

  /// Deletes everything and starts again.
  Future<void> reset() async {
    await _repository.clear();
    state = await _repository.load(state.today);
  }
}

/// Ids for new items: the time in milliseconds, as in the React version.
int newId(Ref ref) => ref.read(clockProvider)().millisecondsSinceEpoch;
