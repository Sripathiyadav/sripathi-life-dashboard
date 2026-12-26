/// Shares a small summary with the widget on the iPhone, which can't sign in.
///
/// The summary has its own address in the cloud, with a long random key in it.
/// The widget can only read it with that key.
abstract interface class PhoneWidgetRepository {
  /// Null while the widget is not set up.
  Future<String?> loadKey();

  /// Sets the widget up and returns its key.
  Future<String> createKey();

  Future<void> publish(String key, Map<String, dynamic> summary);

  /// Takes the summary away. The widget then shows nothing until it is set up
  /// again, with another key.
  Future<void> delete(String key);
}
