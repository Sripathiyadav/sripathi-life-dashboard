enum SyncStatus {
  /// This build has no Firebase project yet.
  notSetUp,

  /// Firebase is still starting.
  starting,
  signedOut,

  /// This device and the account both have progress. The user picks one.
  needsChoice,
  syncing,
  synced,

  /// No internet. Changes wait on this device.
  offline,

  /// The account may not use this Sri OS.
  denied,
  failed,
}

/// Whether this device shares its data with the others.
class SyncState {
  const SyncState(this.status, {this.email = '', this.here, this.account});

  final SyncStatus status;

  /// The signed-in Google account, or empty.
  final String email;

  /// What there is to choose from while [status] is [SyncStatus.needsChoice].
  final ProgressSummary? here;
  final ProgressSummary? account;

  bool get isSignedIn => email.isNotEmpty;

  /// Nothing is shared until the user does something.
  bool get needsUser => const {
    SyncStatus.signedOut,
    SyncStatus.needsChoice,
    SyncStatus.denied,
  }.contains(status);

  /// The account has this device's data, or gets it as soon as it can.
  bool get isShared =>
      isSignedIn &&
      const {
        SyncStatus.syncing,
        SyncStatus.synced,
        SyncStatus.offline,
      }.contains(status);
}

/// Enough to recognise a copy of the data.
class ProgressSummary {
  const ProgressSummary({
    required this.totalXp,
    required this.streak,
    required this.lastActive,
  });

  final int totalXp;
  final int streak;

  /// `YYYY-MM-DD`, or empty.
  final String lastActive;
}
