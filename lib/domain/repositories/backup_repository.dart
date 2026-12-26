import '../models/app_data.dart';

/// Backups as files on this device.
abstract interface class BackupRepository {
  Future<void> export(AppData data, DateTime now);

  /// Lets the user pick a backup and returns [current] with the backup's data
  /// on top. Null when no file was picked. Throws a [FormatException] when the
  /// file is not a backup.
  Future<AppData?> import(AppData current);
}
