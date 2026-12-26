import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../../domain/repositories/notifier.dart';

class BrowserNotifier implements Notifier {
  const BrowserNotifier();

  @override
  bool get isSupported => globalContext.has('Notification');

  @override
  Future<bool> askPermission() async {
    if (!isSupported) return false;
    final answer = await web.Notification.requestPermission().toDart;
    return answer.toDart == 'granted';
  }

  @override
  bool show(String title, String text) {
    if (!isSupported || web.Notification.permission != 'granted') return false;
    try {
      // The tag keeps two open tabs from showing the same message twice.
      web.Notification(
        title,
        web.NotificationOptions(body: text, tag: 'sri-os-reminder'),
      );
      return true;
    } catch (_) {
      // Chrome on Android only allows this from a service worker.
      return false;
    }
  }
}
