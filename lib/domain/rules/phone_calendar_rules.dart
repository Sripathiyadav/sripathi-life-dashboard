import '../models/app_data.dart';
import '../models/phone_event.dart';
import '../models/plan_event.dart';
import 'calendar_rules.dart';
import 'dates.dart';
import 'exam_rules.dart';

/// How far ahead the calendar of the iPhone gets the plans. A repeating plan
/// takes one entry a day, so it goes less far.
const _daysAhead = 365;
const _repeatingDaysAhead = 60;
const _maxEntries = 300;

/// What the calendar "Sri OS" on the iPhone should have from today on.
///
/// Every entry has an `id` of its own. Those with `isFixed` can't be changed
/// from the iPhone: one day of a repeating plan, and exams.
List<Map<String, dynamic>> phoneCalendarOf(AppData data) {
  final today = data.today;
  final lastDay = addDays(today, _daysAhead);
  Map<String, dynamic> entry(
    String id,
    String date,
    String title, {
    String time = '',
    bool isFixed = false,
  }) => {
    'id': id,
    'date': date,
    'time': time,
    'title': title,
    'isFixed': isFixed,
  };
  bool isShown(String date) =>
      date.compareTo(today) >= 0 && date.compareTo(lastDay) <= 0;

  final entries = [
    for (final exam in examsOf(data))
      if (!exam.done && isShown(exam.date))
        entry('exam:${exam.id}', exam.date, '${exam.name} exam', isFixed: true),
    for (final plan in data.events)
      if (plan.repeat.isEmpty && isShown(plan.date))
        entry('${plan.id}', plan.date, plan.title, time: plan.time),
    for (var i = 0; i < _repeatingDaysAhead; i++)
      if (addDays(today, i) case final day)
        for (final plan in eventsOn(data.events, day))
          if (plan.repeat.isNotEmpty)
            entry(
              '${plan.id}@$day',
              day,
              plan.title,
              time: plan.time,
              isFixed: true,
            ),
  ];
  entries.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
  return entries.take(_maxEntries).toList();
}

/// Makes the same change to the plan as on the iPhone. A plan that is gone by
/// now, or repeats, stays as it is.
AppData changePlanFromPhone(AppData data, PhonePlanChange change) =>
    data.copyWith(
      events: [
        for (final plan in data.events)
          if (plan.id != change.planId || plan.repeat.isNotEmpty)
            plan
          else if (!change.isDeleted)
            PlanEvent(
              id: plan.id,
              title: change.title,
              date: change.date,
              time: change.time,
              // A plan moved to another day is open again.
              done: plan.done && plan.date == change.date,
            ),
      ],
    );

/// The events of the iPhone on [day], earliest first.
List<PhoneEvent> phoneEventsOn(List<PhoneEvent> events, String day) => [
  for (final event in events)
    if (day.compareTo(event.date) >= 0 && day.compareTo(event.lastDay) <= 0)
      event,
]..sort((a, b) => a.time.compareTo(b.time));
