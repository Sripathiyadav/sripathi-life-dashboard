import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/app_data.dart';
import 'app_controller.dart';

/// The base of every view model. [S] is what the page shows.
///
/// A page's own state (an open card, the chosen tab) lives in fields of its
/// view model and is gone when the page closes. Saved data lives in the
/// [AppController].
abstract class PageViewModel<S> extends AutoDisposeNotifier<S> {
  /// Builds the page's state from the saved data and the view model's fields.
  S stateFor(AppData data);

  @override
  S build() {
    ref.listen(appControllerProvider, (_, data) => state = stateFor(data));
    return stateFor(data);
  }

  /// The saved data.
  AppData get data => ref.read(appControllerProvider);

  /// Changes and saves the data. Every page updates by itself.
  void update(AppData Function(AppData data) change) =>
      ref.read(appControllerProvider.notifier).update(change);

  /// Shows a change of the view model's own fields.
  void refresh() => state = stateFor(data);
}
