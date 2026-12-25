import '../models/sync_state.dart';

/// Keeps the data of all signed-in devices the same.
///
/// It works on what the `AppDataRepository` saved, so the app never waits for
/// the internet: everything is saved on this device first.
abstract interface class SyncRepository {
  SyncState get state;
  Stream<SyncState> get states;

  /// Fires after another device's changes were saved on this one.
  Stream<void> get incoming;

  Future<void> start();

  /// Opens Google's sign-in window. False when it was closed or blocked.
  Future<bool> signIn();

  /// The data stays on this device and in the account.
  Future<void> signOut();

  /// Answers [SyncStatus.needsChoice]: which copy every device gets.
  Future<void> choose({required bool keepThisDevice});

  /// Call after every save.
  void onSaved();

  /// Tries again after a failure, such as no internet.
  void retry();
}
