import '../catalogue/habits.dart';
import '../models/app_data.dart';
import 'calendar_rules.dart';
import 'dates.dart';
import 'day_rules.dart';
import 'exam_rules.dart';
import 'phone_calendar_rules.dart';

/// The app may stay closed for a while, so the widget knows the plans of the
/// next days too.
const _daysAhead = 14;
const _maxPlans = 20;

/// The widget sends these ids back when a to-do is ticked off.
const _mainTaskId = 'main';
const _habitPrefix = 'habit:';
const _dailyPrefix = 'daily:';
const _extraPrefix = 'extra:';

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
            'id': '$_habitPrefix${habit.id}',
            // "ITSM — 45 min" is too long for a widget.
            'label': habit.label.split(' — ').first,
            'done': data.day.done.contains(habit.id),
          },
      // Your own daily to-dos are habits to the widget: they come back too.
      for (final daily in data.dailies)
        {
          'id': '$_dailyPrefix${daily.id}',
          'label': daily.text,
          'done': data.day.done.contains(daily.tickId),
        },
    ],
    'mainTask': {'text': data.day.mainTask, 'done': data.day.mainTaskDone},
    'extras': [
      for (final extra in extrasOf(data))
        {
          'id': '$_extraPrefix${extra.id}',
          'text': extra.text,
          'done': extra.isDone,
        },
    ],
    'exam': exam == null ? null : {'name': exam.name, 'date': exam.date},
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
    'calendar': phoneCalendarOf(data),
  };
}

/// Ticks off what was tapped on the widget, on the day of [data]. That day may
/// be over by now. What is done already, or gone, changes nothing.
AppData tickTodo(AppData data, String todo) {
  final next = _tick(data, todo);
  // A later day already counts for the streak, so it can't be counted again.
  final isTooLate = data.lastActive.compareTo(data.today) > 0;
  return isTooLate
      ? next.copyWith(
          streak: data.streak,
          lastActive: data.lastActive,
          skipPasses: data.skipPasses,
        )
      : next;
}

AppData _tick(AppData data, String todo) {
  if (todo == _mainTaskId) {
    final isOpen = data.day.mainTask.isNotEmpty && !data.day.mainTaskDone;
    return isOpen ? toggleMainTask(data) : data;
  }
  for (final habit in habits) {
    if (todo == '$_habitPrefix${habit.id}') {
      return data.day.done.contains(habit.id) ? data : toggleHabit(data, habit);
    }
  }
  for (final daily in data.dailies) {
    if (todo == '$_dailyPrefix${daily.id}') {
      return data.day.done.contains(daily.tickId)
          ? data
          : toggleDaily(data, daily);
    }
  }
  for (final extra in data.extras) {
    if (todo == '$_extraPrefix${extra.id}') {
      return extra.isDone ? data : toggleExtra(data, extra.id);
    }
  }
  return data;
}
