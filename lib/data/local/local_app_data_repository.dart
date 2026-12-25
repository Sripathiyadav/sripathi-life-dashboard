import 'dart:convert';

import '../../domain/models/app_data.dart';
import '../../domain/models/day_log.dart';
import '../../domain/repositories/app_data_repository.dart';
import '../app_data_codec.dart';
import 'key_value_store.dart';

/// Keeps the data on this device, under the same names as the React version.
class LocalAppDataRepository implements AppDataRepository {
  LocalAppDataRepository(this._store);

  final KeyValueStore _store;

  /// What each key holds, so that only real changes are written. A damaged
  /// entry therefore stays untouched until you change that section.
  final _saved = <String, String>{};

  static const _prefix = 'sri_';

  /// Section of [AppDataCodec] -> name in the storage.
  static Map<String, String> _keys(String today) => {
    'totalXP': 'sri_total_xp',
    'streak': 'sri_streak',
    'lastActive': 'sri_last_active',
    'jokerDays': 'sri_joker_days',
    'dayData': 'sri_day_$today', // one entry per day
    'projects': 'sri_projects',
    'examSubjects': 'sri_exams',
    'contentItems': 'sri_content',
    'weeklyReviews': 'sri_reviews',
    'weekXPLog': 'sri_week_xp',
    'events': 'sri_events',
    'goals': 'sri_goals',
    'skipPasses': 'sri_skip_passes',
    'lastMode': 'sri_last_mode',
    'whatIfs': 'sri_what_ifs',
    'loan': 'sri_loan',
    'rent': 'sri_rent',
    'moneyEntries': 'sri_money',
    'moneyShares': 'sri_money_shares',
    'jobs': 'sri_jobs',
    'unis': 'sri_unis',
    'reminder': 'sri_reminder',
  };

  @override
  Future<AppData> load(String today) async {
    final data = _read(today);
    _saved
      ..clear()
      ..addAll(_encode(data));
    return data;
  }

  @override
  Future<List<DayLog>> loadDays(List<String> days) async => [
    for (final day in days) _read(day).day,
  ];

  AppData _read(String today) {
    final json = <String, dynamic>{};
    _keys(today).forEach((section, key) {
      final text = _store.read(key);
      if (text == null) return;
      try {
        json[section] = jsonDecode(text);
      } on FormatException {
        // Damaged: this section starts empty.
      }
    });
    return AppDataCodec.decode(
      json,
      fallback: AppData(day: DayLog(date: today)),
    );
  }

  @override
  Future<void> save(AppData data) async {
    _encode(data).forEach((key, text) {
      if (_saved[key] == text) return;
      _store.write(key, text);
      _saved[key] = text;
    });
  }

  @override
  Future<void> clear() async {
    for (final key in _store.keys.toList()) {
      if (key.startsWith(_prefix)) _store.remove(key);
    }
    _saved.clear();
  }

  Map<String, String> _encode(AppData data) {
    final json = AppDataCodec.encode(data);
    return _keys(data.today)
        .map((section, key) => MapEntry(key, jsonEncode(json[section])));
  }
}
