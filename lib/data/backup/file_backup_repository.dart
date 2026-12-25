import 'dart:convert';

import '../../domain/models/app_data.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/rules/dates.dart';
import '../app_data_codec.dart';
import 'backup_files.dart';

/// Backups as JSON files, in the same format as the React version.
class FileBackupRepository implements BackupRepository {
  const FileBackupRepository({
    this.download = downloadTextFile,
    this.pick = pickTextFile,
  });

  final void Function(String name, String text) download;
  final Future<String?> Function() pick;

  @override
  Future<void> export(AppData data, DateTime now) async {
    final json = {
      'exportedAt': now.toUtc().toIso8601String(),
      'version': '2.0',
      ...AppDataCodec.encode(data),
    };
    download(
      'sri-os-backup-${data.today}.json',
      const JsonEncoder.withIndent('  ').convert(json),
    );
  }

  @override
  Future<AppData?> import(AppData current) async {
    final text = await pick();
    if (text == null) return null;
    final json = jsonDecode(text);
    // A file may hold only some sections. The others stay as they are.
    if (json is! Json ||
        !AppDataCodec.encode(current).keys.any(json.containsKey)) {
      throw const FormatException('Not a Sri OS backup');
    }
    // The ticked habits only fit when the backup was made today.
    final exportedAt = DateTime.tryParse('${json['exportedAt']}');
    final isFromToday =
        exportedAt != null && dateKey(exportedAt.toLocal()) == current.today;
    if (!isFromToday) json.remove('dayData');
    return AppDataCodec.decode(json, fallback: current);
  }
}
