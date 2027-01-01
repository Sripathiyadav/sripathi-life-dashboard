/// How the app looks on this device. The names are saved, so never change them.
enum Appearance {
  /// Follows the Mac or the iPhone.
  automatic('Automatic'),
  light('Light'),
  dark('Dark');

  const Appearance(this.label);

  final String label;
}
