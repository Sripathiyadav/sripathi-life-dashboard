/// Shows messages outside the page. In a browser that only works while the app
/// is open in a tab.
abstract interface class Notifier {
  /// False where the browser has no notifications, such as Safari on iPhone.
  bool get isSupported;

  /// Asks the user once. True when messages may be shown.
  Future<bool> askPermission();

  /// Returns false when the message could not be shown.
  bool show(String title, String text);
}
