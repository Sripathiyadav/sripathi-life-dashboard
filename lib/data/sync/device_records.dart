import 'dart:convert';

import '../local/key_value_store.dart';
import '../local/saved_sections.dart';

/// The saved data as small records, so that two devices can change different
/// things at the same time. Every plan, goal, job... and every day is its own
/// record. Its id is the section, and the id of the item after a colon.
///
/// The daily reminder and the look are left out: every device has its own. The
/// events of the iPhone are too, because every device gets them by itself.
class DeviceRecords {
  DeviceRecords(this._store);

  final KeyValueStore _store;

  /// Sections that are one record.
  static const _single = {'totalXP', 'lastMode', 'weekXPLog', 'loan', 'rent'};

  /// These only make sense together, so they share the record "streak".
  static const _streak = {'streak', 'lastActive', 'jokerDays', 'skipPasses'};

  /// Sections saved by id.
  static const _maps = {'projects', 'examSubjects'};

  static const _onlyHere = {'reminder', 'appearance', 'phoneEvents'};

  /// All other sections are lists of items.
  static final _lists = savedSections.keys.toSet().difference({
    ..._single,
    ..._streak,
    ..._maps,
    ..._onlyHere,
  });

  /// Lists whose newest item stands first. The others grow at the end.
  static const _newestFirst = {'contentItems', 'weeklyReviews', 'jobs'};

  static String _idField(String section) =>
      section == 'weeklyReviews' ? 'weekKey' : 'id';

  /// Everything on this device. What can't be read keeps its value from
  /// [lastSynced], so damaged data is never taken for a deletion.
  Map<String, dynamic> read(Map<String, dynamic> lastSynced) {
    final records = <String, dynamic>{};

    void section(String name, String key, void Function(dynamic value) add) {
      final text = _store.read(key);
      if (text == null) return;
      try {
        final value = jsonDecode(text);
        if (value != null) add(value);
      } catch (_) {
        records.removeWhere((id, _) => id.startsWith('$name:'));
        for (final MapEntry(key: id, :value) in lastSynced.entries) {
          if (id == name || id.startsWith('$name:')) records[id] = value;
        }
      }
    }

    for (final name in _single) {
      section(name, savedSections[name]!, (value) => records[name] = value);
    }
    final streak = <String, dynamic>{};
    for (final name in _streak) {
      section('streak', savedSections[name]!, (value) => streak[name] = value);
    }
    if (streak.isNotEmpty) records.putIfAbsent('streak', () => streak);
    for (final name in _maps) {
      section(name, savedSections[name]!, (value) {
        // The oldest saves kept these as a list.
        final byId = value is List
            ? {for (final item in value) item['id'] as String: item}
            : value as Map<String, dynamic>;
        byId.forEach((id, item) => records['$name:$id'] = item);
      });
    }
    for (final name in _lists) {
      section(name, savedSections[name]!, (value) {
        for (final item in value as List) {
          records['$name:${(item as Map)[_idField(name)]!}'] = item;
        }
      });
    }
    for (final key in _store.keys.toList()) {
      if (!key.startsWith(savedDayPrefix)) continue;
      final day = key.substring(savedDayPrefix.length);
      section('day:$day', key, (value) => records['day:$day'] = value);
    }
    return records;
  }

  /// Saves the records of [changed], where null deletes one. [lastSynced] is as
  /// in [read].
  void write(Map<String, dynamic> changed, Map<String, dynamic> lastSynced) {
    String sectionOf(String id) => id.split(':').first;

    changed.forEach((id, value) {
      final name = sectionOf(id);
      if (_single.contains(name)) {
        _save(savedSections[name]!, value);
      } else if (name == 'streak') {
        for (final field in _streak) {
          _save(savedSections[field]!, (value as Map?)?[field]);
        }
      } else if (name == 'day') {
        _save('$savedDayPrefix${id.substring(4)}', value);
      }
    });

    for (final name in changed.keys.map(sectionOf).toSet()) {
      final isMap = _maps.contains(name);
      if (!isMap && !_lists.contains(name)) continue;
      final key = savedSections[name]!;
      final prefix = '$name:';
      final items = {
        for (final MapEntry(key: id, :value) in read(lastSynced).entries)
          if (id.startsWith(prefix)) id: value,
      };
      final added = <String, dynamic>{};
      for (final MapEntry(key: id, :value) in changed.entries) {
        if (!id.startsWith(prefix)) continue;
        if (value == null) {
          items.remove(id);
        } else if (items.containsKey(id)) {
          items[id] = value; // keeps its place in the list
        } else {
          added[id] = value;
        }
      }
      if (isMap) {
        _save(key, {
          for (final MapEntry(key: id, :value) in {...items, ...added}.entries)
            id.substring(prefix.length): value,
        });
        continue;
      }
      // Ids are the time something was made, so they sort by age.
      final byAge = added.keys.toList()..sort();
      _save(
        key,
        _newestFirst.contains(name)
            ? [for (final id in byAge.reversed) added[id], ...items.values]
            : [...items.values, for (final id in byAge) added[id]],
      );
    }
  }

  void _save(String key, dynamic value) =>
      value == null ? _store.remove(key) : _store.write(key, jsonEncode(value));
}
