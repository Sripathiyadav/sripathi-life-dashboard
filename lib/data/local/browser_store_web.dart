import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'key_value_store.dart';

KeyValueStore openBrowserStore() => _BrowserStore();

/// The browser's `localStorage`. It can be switched off or full; the app then
/// keeps working, but does not remember anything.
class _BrowserStore implements KeyValueStore {
  @override
  Iterable<String> get keys =>
      _try(() {
        final storage = web.window.localStorage;
        return [for (var i = 0; i < storage.length; i++) storage.key(i) ?? ''];
      }) ??
      const [];

  @override
  String? read(String key) =>
      _try<String?>(() => web.window.localStorage.getItem(key));

  @override
  void write(String key, String value) =>
      _try(() => web.window.localStorage.setItem(key, value));

  @override
  void remove(String key) =>
      _try(() => web.window.localStorage.removeItem(key));

  T? _try<T>(T Function() action) {
    try {
      return action();
    } catch (error) {
      debugPrint('Browser storage failed: $error');
      return null;
    }
  }
}
