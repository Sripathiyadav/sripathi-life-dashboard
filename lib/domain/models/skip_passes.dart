/// The passes earned with the streak. One pass covers one missed day.
class SkipPasses {
  const SkipPasses({this.left = 0, this.days = 0});

  final int left;

  /// Active days since the last pass was earned. A full week earns the next.
  final int days;
}
