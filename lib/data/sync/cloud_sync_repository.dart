import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/models/sync_state.dart';
import '../../domain/repositories/sync_repository.dart';
import '../local/key_value_store.dart';
import 'cloud.dart';
import 'device_records.dart';
import 'json_merge.dart';

/// Compares three versions of every record: the one on this device, the one in
/// the account, and the one both had last. That shows who changed what, also
/// after days without internet.
class CloudSyncRepository implements SyncRepository {
  CloudSyncRepository({
    required KeyValueStore store,
    required Cloud? cloud,
    this._clock = DateTime.now,
    this.saveDelay = const Duration(seconds: 1),
  }) : _store = store,
       _cloud = cloud,
       _device = DeviceRecords(store),
       _state = SyncState(
         cloud == null ? SyncStatus.notSetUp : SyncStatus.starting,
       );

  final KeyValueStore _store;
  final Cloud? _cloud;
  final DateTime Function() _clock;
  final DeviceRecords _device;

  /// Typing saves with every key, so wait for a short pause.
  final Duration saveDelay;

  static const _linkKey = 'srisync_link';
  static const _recordsPerCall = 100;

  /// Far more than there will ever be. Stops when saving here doesn't work,
  /// such as in a full browser storage.
  static const _maxCalls = 100;

  /// Changes can arrive slightly out of order, so look back a little.
  static const _overlap = Duration(minutes: 5);

  final _states = StreamController<SyncState>.broadcast();
  final _incoming = StreamController<void>.broadcast();
  SyncState _state;
  CloudUser? _user;
  var _isStarted = false;

  /// The values when their time was noted, see [_markChanges].
  Map<String, dynamic> _marked = {};

  /// The account's copy, while the user picks one.
  List<CloudRecord>? _choice;
  StreamSubscription<List<CloudRecord>>? _watching;
  Timer? _timer;
  Future<void> _queue = Future.value();

  @override
  SyncState get state => _state;
  @override
  Stream<SyncState> get states => _states.stream;
  @override
  Stream<void> get incoming => _incoming.stream;

  void _show(
    SyncStatus status, {
    ProgressSummary? here,
    ProgressSummary? account,
  }) {
    // A step that ends after signing out has nothing more to say.
    if (_user == null && status == SyncStatus.synced) return;
    _state = SyncState(
      status,
      email: _user?.email ?? '',
      here: here,
      account: account,
    );
    _states.add(_state);
  }

  @override
  Future<void> start() async {
    final cloud = _cloud;
    if (cloud == null) return;
    try {
      await cloud.start();
    } catch (error) {
      debugPrint('Sync did not start: $error');
      return _show(SyncStatus.offline);
    }
    _isStarted = true;
    cloud.user.listen((user) {
      _stop();
      _user = user;
      if (user == null) return _show(SyncStatus.signedOut);
      _connect();
    });
  }

  @override
  Future<bool> signIn() async => await _cloud?.signIn() ?? false;

  @override
  Future<void> signOut() async {
    _stop();
    await _queue;
    _store.remove(_linkKey);
    await _cloud?.signOut();
  }

  void _stop() {
    _timer?.cancel();
    _watching?.cancel();
    _watching = null;
    _choice = null;
  }

  @override
  void retry() {
    const stopped = {SyncStatus.offline, SyncStatus.denied, SyncStatus.failed};
    if (!stopped.contains(_state.status)) return;
    if (!_isStarted) {
      start();
    } else if (_watching == null) {
      _connect();
    } else {
      _run(_send);
    }
  }

  @override
  void onSaved() {
    final link = _link;
    if (link == null) return;
    _markChanges(link);
    if (_watching == null) return;
    _timer?.cancel();
    _timer = Timer(saveDelay, () => _run(_send));
  }

  /// One step after the other, so that two never work on the same records.
  Future<void> _run(Future<void> Function() step) =>
      _queue = _queue.then((_) async {
        if (_user == null) return;
        try {
          await step();
        } on CloudOffline {
          _show(SyncStatus.offline);
        } on CloudDenied {
          _show(SyncStatus.denied);
        } catch (error, stack) {
          if (_user == null) return;
          debugPrint('Sync failed: $error\n$stack');
          _show(SyncStatus.failed);
        }
      });

  // --- Joining an account -------------------------------------------------

  void _connect() {
    _show(SyncStatus.syncing);
    _run(() async {
      if (_link == null) {
        final account = await _cloud!.loadAll(_user!.id);
        final device = _device.read(const {});
        final saved = {
          for (final record in account)
            if (record.value != null) record.id: record.value,
        };
        if (device.isEmpty || saved.isEmpty || jsonEquals(device, saved)) {
          _join(account, keepThisDevice: saved.isEmpty);
        } else {
          _choice = account;
          return _show(
            SyncStatus.needsChoice,
            here: _summary(device),
            account: _summary(saved),
          );
        }
      }
      await _follow();
    });
  }

  @override
  Future<void> choose({required bool keepThisDevice}) => _run(() async {
    final account = _choice;
    if (account == null) return;
    _choice = null;
    _show(SyncStatus.syncing);
    _join(account, keepThisDevice: keepThisDevice);
    await _follow();
  });

  /// From now on this device and the account belong together. The copy that is
  /// not kept is replaced, not mixed in, or the XP would count twice.
  void _join(List<CloudRecord> account, {required bool keepThisDevice}) {
    if (!keepThisDevice) {
      _device.write({
        for (final id in _device.read(const {}).keys) id: null,
        for (final record in account) record.id: record.value,
      }, const {});
    }
    final link = _Link(userId: _user!.id)..remember(account);
    _markChanges(link);
    if (!keepThisDevice) _incoming.add(null);
  }

  ProgressSummary _summary(Map<String, dynamic> records) {
    final streak = records['streak'];
    T? read<T>(dynamic value) => value is T ? value : null;
    return ProgressSummary(
      totalXp: read<num>(records['totalXP'])?.round() ?? 0,
      streak: read<num>(streak is Map ? streak['streak'] : null)?.round() ?? 0,
      lastActive:
          read<String>(streak is Map ? streak['lastActive'] : null) ?? '',
    );
  }

  Future<void> _follow() async {
    await _send();
    if (_user == null) return;
    await _watching?.cancel();
    final since = (_link?.savedAt ?? 0) - _overlap.inMilliseconds;
    _watching = _cloud!
        .watch(_user!.id, savedAt: since)
        .listen(
          (records) => _run(() async {
            _receive(records);
            await _send();
          }),
          onError: (Object error) {
            _watching?.cancel();
            _watching = null;
            _run(() async => throw error);
          },
        );
  }

  // --- Sending and receiving ----------------------------------------------

  /// Sends what changed on this device.
  Future<void> _send() async {
    for (var call = 0; call < _maxCalls; call++) {
      final link = _link;
      if (link == null) return;
      final device = _device.read(link.values);
      final changed = link.changedIds(device).take(_recordsPerCall).toList();
      if (changed.isEmpty) return _show(SyncStatus.synced);
      _show(SyncStatus.syncing);
      final now = _clock().millisecondsSinceEpoch;
      final results = await _cloud!.change(link.userId, {
        for (final id in changed)
          id: (
            changedAt: link.changedAt[id] ?? now,
            value: (current) => mergeJson(
              path: id,
              base: link.values[id],
              mine: device[id],
              theirs: current?.value,
              mineIsNewer:
                  (link.changedAt[id] ?? now) >= (current?.changedAt ?? 0),
            ),
          ),
      });
      // The user may have gone on while this was on its way.
      _apply(results, sent: device);
    }
    throw StateError('The changes do not stay saved');
  }

  /// Saves what other devices changed.
  void _receive(List<CloudRecord> records) {
    final link = _link;
    if (link == null) return;
    final news = [
      for (final record in records)
        if (record.version > (link.versions[record.id] ?? 0)) record,
    ];
    link.savedAt = records.fold(
      link.savedAt,
      (latest, r) => r.savedAt > latest ? r.savedAt : latest,
    );
    _saveLink(link);
    if (news.isNotEmpty) _apply(news);
  }

  /// Joins [records] with this device. [sent] is what they were made from; for
  /// changes of other devices that is the last common version.
  void _apply(List<CloudRecord> records, {Map<String, dynamic>? sent}) {
    final link = _link;
    if (link == null) return;
    final device = _device.read(link.values);
    final from = sent ?? link.values;
    final changed = <String, dynamic>{};
    for (final record in records) {
      final id = record.id;
      final merged = mergeJson(
        path: id,
        base: from[id],
        mine: device[id],
        theirs: record.value,
        mineIsNewer: (link.changedAt[id] ?? 0) >= record.changedAt,
      );
      if (!jsonEquals(merged, device[id])) changed[id] = merged;
    }
    if (changed.isNotEmpty) _device.write(changed, link.values);
    link.remember(records);
    _markChanges(link);
    if (changed.isNotEmpty) _incoming.add(null);
  }

  // --- What both had last -------------------------------------------------

  /// Null before this device has joined the account that is signed in.
  _Link? get _link {
    final text = _store.read(_linkKey);
    if (text == null) return null;
    try {
      final link = _Link.fromJson(jsonDecode(text) as Map<String, dynamic>);
      return _user == null || link.userId == _user!.id ? link : null;
    } catch (_) {
      return null;
    }
  }

  void _saveLink(_Link link) => _store.write(_linkKey, jsonEncode(link));

  /// Notes the time of every new change, also without internet, so that later
  /// the newer one can win.
  void _markChanges(_Link link) {
    final device = _device.read(link.values);
    final now = _clock().millisecondsSinceEpoch;
    link.changedAt = {
      for (final id in link.changedIds(device))
        id: jsonEquals(_marked[id] ?? device[id], device[id])
            ? link.changedAt[id] ?? now
            : now,
    };
    _marked = device;
    _saveLink(link);
  }

  void dispose() {
    _stop();
    _states.close();
    _incoming.close();
  }
}

/// What this device and the account had in common last.
class _Link {
  _Link({required this.userId});

  _Link.fromJson(Map<String, dynamic> json)
    : userId = json['userId'] as String,
      savedAt = json['savedAt'] as int,
      values = json['values'] as Map<String, dynamic>,
      versions = (json['versions'] as Map).cast<String, int>(),
      changedAt = (json['changedAt'] as Map).cast<String, int>();

  final String userId;

  /// The newest change received, on the server's clock.
  int savedAt = 0;
  Map<String, dynamic> values = {};
  Map<String, int> versions = {};

  /// When records were changed here that the account doesn't have yet.
  Map<String, int> changedAt = {};

  void remember(List<CloudRecord> records) {
    for (final record in records) {
      versions[record.id] = record.version;
      record.value == null
          ? values.remove(record.id)
          : values[record.id] = record.value;
    }
  }

  Iterable<String> changedIds(Map<String, dynamic> device) => {
    ...device.keys,
    ...values.keys,
  }.where((id) => !jsonEquals(device[id], values[id]));

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'savedAt': savedAt,
    'values': values,
    'versions': versions,
    'changedAt': changedAt,
  };
}
