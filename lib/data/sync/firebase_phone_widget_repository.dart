import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/phone_event.dart';
import '../../domain/models/widget_tick.dart';
import '../../domain/repositories/phone_widget_repository.dart';
import '../app_data_codec.dart';

/// The key is under `users/{user id}/private/widget`, and the summary is JSON
/// text under `widgets/{key}`. Below that, `ticks` has what was ticked off on the
/// widget, `plans` the plans changed in the calendar of the iPhone, and
/// `calendar` its other events. Only used while the user is signed in.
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

  CollectionReference<Map<String, dynamic>> _planChanges(String key) =>
      _summary(key).collection('plans');

  DocumentReference<Map<String, dynamic>> _phoneCalendar(String key) =>
      _summary(key).collection('calendar').doc('phone');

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
  Stream<List<WidgetTick>> ticks(String key) => _takeAll(
    _ticks(key),
    (_, data) =>
        WidgetTick(todo: data['todo'] as String, date: data['date'] as String),
  );

  @override
  Stream<List<PhonePlanChange>> planChanges(String key) => _takeAll(
    _planChanges(key),
    (id, data) => PhonePlanChange(
      planId: int.tryParse(id) ?? 0,
      title: data['title'] as String,
      date: data['date'] as String,
      time: data['time'] as String,
    ),
  );

  @override
  Stream<List<PhoneEvent>> phoneEvents(String key) =>
      _phoneCalendar(key).snapshots().map((doc) {
        final text = doc.data()?['json'] as String?;
        return [
          if (text != null)
            for (final event in jsonDecode(text) as List)
              AppDataCodec.readPhoneEvent(event as Map<String, dynamic>),
        ];
      });

  Stream<List<T>> _takeAll<T>(
    CollectionReference<Map<String, dynamic>> notes,
    T Function(String id, Map<String, dynamic> data) read,
  ) => notes.snapshots().asyncMap(
    (found) async => [
      for (final doc in found.docs)
        if (await _take(doc.reference) case final data?) read(doc.id, data),
    ],
  );

  /// Deletes a note of the iPhone and returns it, or null when another device
  /// was faster.
  Future<Map<String, dynamic>?> _take(
    DocumentReference<Map<String, dynamic>> note,
  ) => _firestore.runTransaction((transaction) async {
    final data = (await transaction.get(note)).data();
    if (data != null) transaction.delete(note);
    return data;
  });

  @override
  Future<void> delete(String key) async {
    for (final notes in [_ticks(key), _planChanges(key)]) {
      for (final note in (await notes.get()).docs) {
        await note.reference.delete();
      }
    }
    await _phoneCalendar(key).delete();
    await _summary(key).delete();
    await _settings.delete();
  }
}
