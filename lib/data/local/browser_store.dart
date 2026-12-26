/// The browser's storage on the web. Tests run without a browser, so there the
/// stub is used.
library;

export 'browser_store_stub.dart'
    if (dart.library.js_interop) 'browser_store_web.dart';
