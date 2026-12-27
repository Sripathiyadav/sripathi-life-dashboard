/// A to-do that comes up once, such as the salon or going out. It stays on the
/// Today page until it is ticked off or deleted.
class ExtraTodo {
  const ExtraTodo({required this.id, required this.text, this.doneOn = ''});

  final int id;
  final String text;

  /// The day it was ticked off, or empty while it is open.
  final String doneOn;

  bool get isDone => doneOn.isNotEmpty;
}
