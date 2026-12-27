import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/widget_tick.dart';
import '../../domain/repositories/phone_widget_repository.dart';

/// The key is under `users/{user id}/private/widget`, and the summary is JSON
/// text under `widgets/{key}`. What was ticked off on the widget waits under
/// `widgets/{key}/ticks`. Only used while the user is signed in.
class FirebasePhoneWidgetRepository implements PhoneWidgetRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _settings => _firestore
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('private')
      .doc('widget');

  DocumentReference<Map<String, dynamic>> _summary(String key) =>
      _firestore.collection('widgets').doc(key);

  CollectionReference<Map<String, dynamic>> _ticks(String key) =>
      _summary(key).collection('ticks');

  @override
  Future<String?> loadKey() async =>
      (await _settings.get()).data()?['key'] as String?;

  @override
  Future<String> createKey() async {
    final random = Random.secure();
    final key = base64Url
        .encode([for (var i = 0; i < 32; i++) random.nextInt(256)])
        .replaceAll('=', '');
    await _settings.set({'key': key});
    return key;
  }

  @override
  Future<void> publish(String key, Map<String, dynamic> summary) => _summary(
    key,
  ).set({'json': jsonEncode(summary), 'savedAt': FieldValue.serverTimestamp()});

  @override
  Stream<List<WidgetTick>> ticks(String key) => _ticks(key)
      .snapshots()
      .asyncMap(
        (ticks) async => [
          for (final doc in ticks.docs) ?await _take(doc.reference),
        ],
      );

  /// Deletes a tick and returns it, or null when another device was faster.
  Future<WidgetTick?> _take(DocumentReference<Map<String, dynamic>> tick) =>
      _firestore.runTransaction((transaction) async {
        final data = (await transaction.get(tick)).data();
        if (data == null) return null;
        transaction.delete(tick);
        return WidgetTick(
          todo: data['todo'] as String,
          date: data['date'] as String,
        );
      });

  @override
  Future<void> delete(String key) async {
    for (final tick in (await _ticks(key).get()).docs) {
      await tick.reference.delete();
    }
    await _summary(key).delete();
    await _settings.delete();
  }
}
