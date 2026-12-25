import 'package:firebase_core/firebase_core.dart';

/// The Firebase project of Sri OS. Null until it exists; the app then keeps
/// everything on this device.
///
/// These values are public: every visitor of the website gets them. What keeps
/// the data private is the login and `firestore.rules`.
const FirebaseOptions? firebaseOptions = _emulatorHost == ''
    ? null
    : FirebaseOptions(
        apiKey: 'demo',
        appId: 'demo',
        messagingSenderId: 'demo',
        projectId: 'demo-sri-os',
      );

const _emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR');

/// Set to try sync without the real project, see the README. Normally empty.
const firebaseEmulatorHost = _emulatorHost;
