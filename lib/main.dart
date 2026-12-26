import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'app/app_controller.dart';
import 'app/phone_widget_controller.dart';
import 'app/sync_controller.dart';
import 'data/local/browser_store.dart';
import 'data/local/local_app_data_repository.dart';
import 'data/sync/cloud_sync_repository.dart';
import 'data/sync/firebase_cloud.dart';
import 'data/sync/firebase_phone_widget_repository.dart';
import 'domain/rules/dates.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // addresses like /exams instead of /#/exams

  final store = openBrowserStore();
  final repository = LocalAppDataRepository(store);
  final savedData = await repository.load(dateKey(DateTime.now()));

  runApp(
    ProviderScope(
      overrides: [
        appDataRepositoryProvider.overrideWithValue(repository),
        savedDataProvider.overrideWithValue(savedData),
        syncRepositoryProvider.overrideWithValue(
          CloudSyncRepository(store: store, cloud: FirebaseCloud()),
        ),
        phoneWidgetRepositoryProvider.overrideWithValue(
          FirebasePhoneWidgetRepository(),
        ),
      ],
      child: const SriOsApp(),
    ),
  );
}
