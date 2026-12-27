/// A to-do that was ticked off on the widget of the iPhone.
class WidgetTick {
  const WidgetTick({required this.todo, required this.date});

  /// See `tickTodo` in `phone_widget_rules.dart`.
  final String todo;

  /// The day it was ticked off, `YYYY-MM-DD`.
  final String date;
}
