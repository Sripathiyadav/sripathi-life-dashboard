/// A to-do of your own that comes back every day, until you delete it. The
/// habits of a mode are in `domain/catalogue/habits.dart`.
class DailyTodo {
  const DailyTodo({required this.id, required this.text});

  final int id;
  final String text;

  /// The name its tick is saved under, next to the habits of the day.
  String get tickId => 'daily:$id';
}
