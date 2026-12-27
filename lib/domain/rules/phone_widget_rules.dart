import '../catalogue/habits.dart';
import '../models/app_data.dart';
import 'calendar_rules.dart';
import 'dates.dart';
import 'day_rules.dart';
import 'exam_rules.dart';

/// The app may stay closed for a while, so the widget knows the plans of the
/// next days too.
const _daysAhead = 14;
const _maxPlans = 20;

/// All that the widget on the iPhone gets to see. Money, jobs, universities and
/// notes stay out, because everyone with the widget's key can read it.
Map<String, dynamic> phoneWidgetSummaryOf(AppData data) {
  final mode = data.day.mode;
  final exam = nextExam(examsOf(data), data.today);
  return {
    'date': data.today,
    'streak': data.streak,
    'habits': [
      for (final habit in habits)
        if (mode == null || habit.modes.contains(mode))
          {
            // "ITSM — 45 min" is too long for a widget.
            'label': habit.label.split(' — ').first,
            'done': data.day.done.contains(habit.id),
          },
    ],
    'mainTask': {'text': data.day.mainTask, 'done': data.day.mainTaskDone},
    'extras': [
      for (final extra in extrasOf(data))
        {'text': extra.text, 'done': extra.isDone},
    ],
    'exam': exam == null ? null : {'name': exam.name, 'date': exam.date},
    // Only the first version of the script shows the streak and the plans.
    'plans': [
      for (var i = 0; i < _daysAhead; i++)
        for (final plan in eventsOn(data.events, addDays(data.today, i)))
          if (!plan.done)
            {
              'date': addDays(data.today, i),
              'time': plan.time,
              'title': plan.title,
            },
    ].take(_maxPlans).toList(),
  };
}
