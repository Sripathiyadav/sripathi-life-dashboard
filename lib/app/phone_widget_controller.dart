import 'dart:async';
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

/// Keeps the summary for the widget on the iPhone up to date, and saves
/// what was tapped there or changed in its calendar.
class PhoneWidgetController extends Notifier<String?> {
  PhoneWidgetRepository get _repository =>
      ref.read(phoneWidgetRepositoryProvider);

  /// The summary sent last, as text.
  var _sent = '';

  /// What comes from the iPhone. Empty while nothing is set up.
  var _listening = <StreamSubscription<void>>[];

  /// How many of them have not said anything yet. Before that, a summary could
  /// miss a change, and the iPhone would take its own change back.
  var _unheard = 0;

  @override
  String? build() {
    // Every change of the data ends in "synced", and by then this device also
    // has what the others changed.
    ref.listen(syncControllerProvider, (_, sync) {
      if (sync.status == SyncStatus.synced) _publish();
      if (sync.status == SyncStatus.signedOut) _forget();
    });
    ref.onDispose(_stop);
    return null;
  }

  /// False when it did not work.
  Future<bool> setUp() => _try(() async {
    state = await _repository.loadKey() ?? await _repository.createKey();
    await _send(state!);
    if (_listening.isEmpty) _listen(state!);
  });

  /// False when it did not work.
  Future<bool> turnOff() => _try(() async {
    if (state case final key?) await _repository.delete(key);
    _forget();
    await ref.read(appControllerProvider.notifier).showPhoneEvents(const []);
  });

  Future<void> _publish() => _try(() async {
    final key = state ??= await _repository.loadKey();
    if (key == null) {
      final app = ref.read(appControllerProvider.notifier);
      return app.showPhoneEvents(const []); // turned off on another device
    }
    if (_listening.isEmpty) {
      _listen(key); // sends the summary once everything is in it
    } else {
      await _send(key);
    }
  });

  void _listen(String key) {
    final app = ref.read(appControllerProvider.notifier);
    _listening = [
      _on(_repository.ticks(key), key, app.tickFromWidget),
      _on(_repository.planChanges(key), key, app.changePlansFromPhone),
      _on(_repository.phoneEvents(key), key, app.showPhoneEvents),
    ];
    _unheard = _listening.length;
  }

  /// Gives what comes from the iPhone to [save], and sends the new summary.
  StreamSubscription<void> _on<T>(
    Stream<T> news,
    String key,
    Future<void> Function(T value) save,
  ) {
    var isHeard = false;
    Future<void> sendNow() async {
      if (!isHeard) _unheard--;
      isHeard = true;
      await _send(key);
    }

    return news.listen(
      (value) => _try(() async {
        await save(value);
        await sendNow();
      }),
      onError: (Object error) => _try(() async {
        debugPrint('No news from the iPhone: $error');
        await sendNow();
      }),
    );
  }

  Future<void> _send(String key) async {
    if (_unheard > 0) return;
    final summary = phoneWidgetSummaryOf(ref.read(appControllerProvider));
    final text = jsonEncode(summary);
    if (text == _sent) return;
    await _repository.publish(key, summary);
    _sent = text;
  }

  void _stop() {
    for (final subscription in _listening) {
      subscription.cancel();
    }
    _listening = [];
    _unheard = 0;
  }

  void _forget() {
    _stop();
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
