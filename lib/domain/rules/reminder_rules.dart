import '../models/app_data.dart';
import 'xp_rules.dart';

/// The text of the daily reminder, or null while there is nothing to say: it is
/// off, too early, already shown, or everything is done.
String? dueReminder(AppData data, DateTime now) {
  final reminder = data.reminder;
  final time =
      '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}';
  if (!reminder.isOn ||
      reminder.lastShown == data.today ||
      time.compareTo(reminder.time) < 0) {
    return null;
  }
  final day = data.day;
  final mode = day.mode;
  final open = mode == null
      ? const <String>[]
      : [
          for (final habit in habitsFor(mode))
            if (!day.done.contains(habit.id)) habit.label,
        ];
  final dailies = [
    for (final daily in data.dailies)
      if (!day.done.contains(daily.tickId)) daily.text,
  ];
  final extras = [
    for (final extra in data.extras)
      if (!extra.isDone) extra.text,
  ];
  final lines = [
    if (mode == null) 'Pick your mode and start with one habit.',
    if (day.mainTask.isNotEmpty && !day.mainTaskDone)
      'Main task: ${day.mainTask}',
    if (extras.isNotEmpty) 'Extra: ${extras.join(', ')}',
    if (open.isNotEmpty || dailies.isNotEmpty)
      'Still open: ${[...open, ...dailies].join(', ')}',
  ];
  return lines.isEmpty ? null : lines.join('\n');
}
