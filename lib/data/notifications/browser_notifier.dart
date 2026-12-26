/// Notifications of the browser. Tests use the stub.
library;

export 'browser_notifier_stub.dart'
    if (dart.library.js_interop) 'browser_notifier_web.dart';
