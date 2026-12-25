import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/sync_state.dart';
import '../domain/repositories/sync_repository.dart';
import 'app_controller.dart';

/// Set in `main.dart`, and by the tests.
final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => throw UnimplementedError('Set in main.dart'),
);

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);

/// Connects the app's data with the user's other devices.
class SyncController extends Notifier<SyncState> {
  SyncRepository get _sync => ref.read(syncRepositoryProvider);

  @override
  SyncState build() {
    final sync = ref.watch(syncRepositoryProvider);
    final states = sync.states.listen((next) => state = next);
    final incoming = sync.incoming.listen(
      (_) => ref.read(appControllerProvider.notifier).reload(),
    );
    ref.onDispose(states.cancel);
    ref.onDispose(incoming.cancel);
    // Every change is on this device by the time the app hears of it.
    ref.listen(appControllerProvider, (_, _) => sync.onSaved());
    sync.start();
    return sync.state;
  }

  /// Returns the message to show, or null.
  Future<String?> signIn() async => await _sync.signIn()
      ? null
      : '❌ Not signed in. If no Google window opened, allow pop-ups for this '
            'page.';

  Future<void> signOut() => _sync.signOut();

  Future<void> choose({required bool keepThisDevice}) =>
      _sync.choose(keepThisDevice: keepThisDevice);

  void retry() => _sync.retry();
}
