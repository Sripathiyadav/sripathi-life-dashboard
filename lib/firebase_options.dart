import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// The Firebase project of Sri OS, "Life-OS" in the console, in the layout of
/// `flutterfire configure`. Sri OS only runs on the web.
///
/// These values are public: every visitor of the website gets them. What keeps
/// the data private is the login and `firestore.rules`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      isLiveSite ? web.copyWith(authDomain: _liveSite) : web;

  static const _liveSite = 'sripathi-os.netlify.app';

  /// There the sign-in pages come from the same address as the app, see
  /// `web/_redirects`. Safari blocks them from any other one.
  static bool get isLiveSite => Uri.base.host == _liveSite;

  static const web = FirebaseOptions(
    apiKey: 'AIzaSyDKhKWd7Jusi-91sqk_GuS2ZX0vtFbtbK0',
    appId: '1:944142861415:web:22e8731c0c2d38cfdf40c2',
    messagingSenderId: '944142861415',
    projectId: 'life-os-d30c0',
    authDomain: 'life-os-d30c0.firebaseapp.com',
    storageBucket: 'life-os-d30c0.firebasestorage.app',
  );
}
