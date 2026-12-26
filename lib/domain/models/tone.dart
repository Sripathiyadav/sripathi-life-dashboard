/// What a colour says. The theme decides which colour that is, see `toneColor`,
/// so that one colour always means the same thing.
enum Tone {
  /// Nothing to point out.
  neutral,

  /// Going on right now.
  active,

  /// Reached or safe.
  good,

  /// Needs you soon.
  attention,

  /// Late, missing or lost.
  bad,
}
