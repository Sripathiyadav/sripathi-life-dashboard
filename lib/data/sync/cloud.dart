/// One saved thing in the account.
class CloudRecord {
  const CloudRecord({
    required this.id,
    required this.value,
    required this.version,
    required this.changedAt,
    this.savedAt = 0,
  });

  final String id;

  /// Decoded JSON, or null for something that was deleted.
  final dynamic value;

  /// Goes up by one with every change.
  final int version;

  /// When the user made the change, on their device's clock, in milliseconds.
  final int changedAt;

  /// When it arrived in the account, on the server's clock, in milliseconds.
  final int savedAt;
}

class CloudUser {
  const CloudUser({required this.id, required this.email});

  final String id;
  final String email;
}

/// A change for the account. [value] works out the new value from the one that
/// is there now; it may be called more than once.
typedef CloudChange = ({
  int changedAt,
  dynamic Function(CloudRecord? current) value,
});

class CloudOffline implements Exception {}

class CloudDenied implements Exception {}

/// The account in the cloud. Calls throw [CloudOffline] or [CloudDenied].
abstract interface class Cloud {
  Future<void> start();
  Stream<CloudUser?> get user;

  /// False when the window was closed or blocked.
  Future<bool> signIn();
  Future<void> signOut();

  Future<List<CloudRecord>> loadAll(String userId);

  /// What arrived after [savedAt], and then every new change as it happens.
  Stream<List<CloudRecord>> watch(String userId, {required int savedAt});

  /// Applies [changes] by record id, all or none, and returns the results.
  Future<List<CloudRecord>> change(
    String userId,
    Map<String, CloudChange> changes,
  );
}
