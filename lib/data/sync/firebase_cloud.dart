import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:web/web.dart' as web;

import '../../firebase_options.dart';
import 'cloud.dart';

/// Set to try sync without the real project, see the README. Normally empty.
const _emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR');

/// The account in Firebase. Every record is one document under
/// `users/{user id}/records`, with its value as JSON text.
class FirebaseCloud implements Cloud {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _records(String userId) =>
      _firestore.collection('users').doc(userId).collection('records');

  @override
  Future<void> start() async {
    // Here and not in main, so that the app also opens without internet.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    // The app has its own copy on the device. A second one would only hide
    // that there is no internet.
    _firestore.settings = const Settings(persistenceEnabled: false);
    if (_emulatorHost.isNotEmpty) {
      await _auth.useAuthEmulator(_emulatorHost, 9099);
      _firestore.useFirestoreEmulator(_emulatorHost, 8080);
    }
  }

  @override
  Stream<CloudUser?> get user => _auth.authStateChanges().map(
    (user) => user == null
        ? null
        : CloudUser(id: user.uid, email: user.email ?? 'your account'),
  );

  @override
  Future<bool> signIn() async {
    try {
      if (_emulatorHost.isNotEmpty) {
        await _auth.signInWithCredential(_emulatorLogin);
      } else if (_isOnHomeScreen) {
        // The app loads again afterwards and is signed in then.
        await _auth.signInWithRedirect(GoogleAuthProvider());
      } else {
        await _auth.signInWithPopup(GoogleAuthProvider());
      }
      return true;
    } on FirebaseAuthException {
      return false;
    }
  }

  /// Opened from its icon, the app has no tabs, and a pop-up can't reliably
  /// report back to it. The way without one needs the site's own address, see
  /// [DefaultFirebaseOptions].
  static bool get _isOnHomeScreen =>
      DefaultFirebaseOptions.isLiveSite &&
      web.window.matchMedia('(display-mode: standalone)').matches;

  /// The emulator takes any made-up Google account.
  static final _emulatorLogin = GoogleAuthProvider.credential(
    idToken: jsonEncode({
      'sub': 'demo',
      'email': 'demo@example.com',
      'email_verified': true,
    }),
  );

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<List<CloudRecord>> loadAll(String userId) =>
      _translateErrors(() async {
        final result = await _records(userId)
            .get(const GetOptions(source: Source.server));
        return [for (final doc in result.docs) _read(doc)];
      });

  @override
  Stream<List<CloudRecord>> watch(String userId, {required int savedAt}) =>
      _records(userId)
          .where(
            'savedAt',
            isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(savedAt),
          )
          .snapshots()
          .map(
            (result) => [
              for (final change in result.docChanges)
                if (change.type != DocumentChangeType.removed)
                  _read(change.doc),
            ],
          )
          .handleError((Object error) => throw _translate(error));

  @override
  Future<List<CloudRecord>> change(
    String userId,
    Map<String, CloudChange> changes,
  ) => _translateErrors(
    () => _firestore.runTransaction((transaction) async {
      final ids = changes.keys.toList();
      final docs = await Future.wait([
        for (final id in ids) transaction.get(_records(userId).doc(id)),
      ]);
      final results = <CloudRecord>[];
      for (final (i, id) in ids.indexed) {
        final current = docs[i].exists ? _read(docs[i]) : null;
        final change = changes[id]!;
        final result = CloudRecord(
          id: id,
          value: change.value(current),
          version: (current?.version ?? 0) + 1,
          changedAt: change.changedAt,
        );
        transaction.set(docs[i].reference, {
          'json': jsonEncode(result.value),
          'version': result.version,
          'changedAt': result.changedAt,
          'savedAt': FieldValue.serverTimestamp(),
        });
        results.add(result);
      }
      return results;
    }, timeout: const Duration(seconds: 20)),
  );

  static CloudRecord _read(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return CloudRecord(
      id: doc.id,
      value: jsonDecode(data['json'] as String),
      version: (data['version'] as num).toInt(),
      changedAt: (data['changedAt'] as num).toInt(),
      savedAt: (data['savedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0,
    );
  }

  static Future<T> _translateErrors<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw _translate(error);
    }
  }

  /// Errors inside a transaction arrive as plain text on the web, so this looks
  /// at the text for all of them.
  static Object _translate(Object error) {
    final text = '$error';
    bool isOneOf(List<String> codes) =>
        codes.any((code) => text.contains('/$code]'));
    if (isOneOf(['permission-denied', 'unauthenticated'])) return CloudDenied();
    if (isOneOf(['unavailable', 'deadline-exceeded'])) return CloudOffline();
    return error;
  }
}
