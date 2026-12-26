import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/sync_state.dart';
import '../domain/repositories/phone_widget_repository.dart';
import '../domain/rules/phone_widget_rules.dart';
import 'app_controller.dart';
import 'sync_controller.dart';

/// Set in `main.dart`, and by the tests.
final phoneWidgetRepositoryProvider = Provider<PhoneWidgetRepository>(
  (ref) => throw UnimplementedError('Set in main.dart'),
);

/// The key of the widget on the iPhone, or null while it is not set up.
final phoneWidgetControllerProvider =
    NotifierProvider<PhoneWidgetController, String?>(PhoneWidgetController.new);

/// Keeps the summary for the widget on the iPhone up to date.
class PhoneWidgetController extends Notifier<String?> {
  PhoneWidgetRepository get _repository =>
      ref.read(phoneWidgetRepositoryProvider);

  /// The summary sent last, as text.
  var _sent = '';

  @override
  String? build() {
    // Every change of the data ends in "synced", and by then this device also
    // has what the others changed.
    ref.listen(syncControllerProvider, (_, sync) {
      if (sync.status == SyncStatus.synced) _publish();
      if (sync.status == SyncStatus.signedOut) _forget();
    });
    return null;
  }

  /// False when it did not work.
  Future<bool> setUp() => _try(() async {
    state = await _repository.loadKey() ?? await _repository.createKey();
    await _send(state!);
  });

  /// False when it did not work.
  Future<bool> turnOff() => _try(() async {
    if (state case final key?) await _repository.delete(key);
    _forget();
  });

  Future<void> _publish() => _try(() async {
    final key = state ??= await _repository.loadKey();
    if (key != null) await _send(key);
  });

  Future<void> _send(String key) async {
    final summary = phoneWidgetSummaryOf(ref.read(appControllerProvider));
    final text = jsonEncode(summary);
    if (text == _sent) return;
    await _repository.publish(key, summary);
    _sent = text;
  }

  void _forget() {
    state = null;
    _sent = '';
  }

  Future<bool> _try(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (error) {
      debugPrint('The iPhone widget has a problem: $error');
      return false;
    }
  }
}
