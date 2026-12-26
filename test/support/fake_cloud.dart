import 'dart:async';
import 'dart:convert';

import 'package:sri_os/data/sync/cloud.dart';

/// The account that several [FakeCloud]s share.
class FakeAccount {
  final records = <String, CloudRecord>{};
  final _changes = StreamController<List<CloudRecord>>.broadcast();
  var _time = 1000000000000;

  /// What is saved, without the deleted things.
  Map<String, dynamic> get values => {
    for (final record in records.values)
      if (record.value != null) record.id: record.value,
  };
}

/// One device's connection to a [FakeAccount].
class FakeCloud implements Cloud {
  FakeCloud(this.account);

  final FakeAccount account;
  final _user = StreamController<CloudUser?>();
  final _reconnected = StreamController<List<CloudRecord>>.broadcast();
  var _isOnline = true;

  bool get isOnline => _isOnline;

  /// Coming back brings everything that was missed.
  set isOnline(bool value) {
    _isOnline = value;
    if (value) _reconnected.add(account.records.values.toList());
  }

  void _check() {
    if (!isOnline) throw CloudOffline();
  }

  @override
  Future<void> start() async => _user.add(null);
  @override
  Stream<CloudUser?> get user => _user.stream;

  @override
  Future<bool> signIn() async {
    _user.add(const CloudUser(id: 'sri', email: 'demo@example.com'));
    return true;
  }

  @override
  Future<void> signOut() async => _user.add(null);

  @override
  Future<List<CloudRecord>> loadAll(String userId) async {
    _check();
    return account.records.values.toList();
  }

  @override
  Stream<List<CloudRecord>> watch(String userId, {required int savedAt}) =>
      Stream.multi((listener) {
        listener.add([
          for (final record in account.records.values)
            if (record.savedAt > savedAt) record,
        ]);
        final changes = account._changes.stream
            .where((_) => isOnline)
            .listen(listener.add);
        final missed = _reconnected.stream.listen(listener.add);
        listener.onCancel = () {
          changes.cancel();
          missed.cancel();
        };
      });

  @override
  Future<List<CloudRecord>> change(
    String userId,
    Map<String, CloudChange> changes,
  ) async {
    await Future<void>.delayed(Duration.zero);
    _check();
    final results = [
      for (final MapEntry(key: id, value: change) in changes.entries)
        CloudRecord(
          id: id,
          // Through text and back, as in the real one.
          value: jsonDecode(jsonEncode(change.value(account.records[id]))),
          version: (account.records[id]?.version ?? 0) + 1,
          changedAt: change.changedAt,
          savedAt: ++account._time,
        ),
    ];
    for (final record in results) {
      account.records[record.id] = record;
    }
    account._changes.add(results);
    return results;
  }
}
