import 'key_value_store.dart';

/// The app is built for the web only. To run it on a phone, save with a
/// package such as `shared_preferences` here.
KeyValueStore openBrowserStore() =>
    throw UnsupportedError('Sri OS saves in a browser. Run it on the web.');
