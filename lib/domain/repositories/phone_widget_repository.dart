import '../models/phone_event.dart';
import '../models/widget_tick.dart';

/// Shares a small summary with the widget on the iPhone, which can't sign in.
///
/// The summary has its own address in the cloud, with a long random key in it.
/// With that key the widget can read it, and send which to-dos were ticked
/// off.
abstract interface class PhoneWidgetRepository {
  /// Null while the widget is not set up.
  Future<String?> loadKey();

  /// Sets the widget up and returns its key.
  Future<String> createKey();

  Future<void> publish(String key, Map<String, dynamic> summary);

  /// The to-dos ticked off on the widget, as they come in. The first event may
  /// be empty. Every tick arrives once, even with several devices open.
  Stream<List<WidgetTick>> ticks(String key);

  /// The plans changed in the calendar of the iPhone. They come like [ticks].
  Stream<List<PhonePlanChange>> planChanges(String key);

  /// The other events in the calendar of the iPhone, all of them every time.
  Stream<List<PhoneEvent>> phoneEvents(String key);

  /// Takes the summary away. The widget then shows nothing until it is set up
  /// again, with another key.
  Future<void> delete(String key);
}
