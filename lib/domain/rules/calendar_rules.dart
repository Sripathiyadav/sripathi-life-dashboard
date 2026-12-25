import '../models/app_data.dart';
import '../models/job_application.dart';
import '../models/plan_event.dart';
import 'dates.dart';
import 'exam_rules.dart';
import 'project_rules.dart';

/// The plans on [day], earliest first. A plan falls on its own date, and from
/// then on every weekday it repeats on.
List<PlanEvent> eventsOn(List<PlanEvent> events, String day) => [
  for (final event in events)
    if (event.date == day ||
        (day.compareTo(event.date) > 0 &&
            event.repeat.contains(weekdayOf(day))))
      event,
]..sort((a, b) => a.time.compareTo(b.time));

/// Open exams, deadlines, interviews and the start of the repayment, which are edited on their own pages.
List<FixedDate> fixedDatesOf(AppData data) => [
  for (final exam in examsOf(data))
    if (exam.date.isNotEmpty && !exam.done)
      FixedDate(
        date: exam.date,
        title: '📚 ${exam.name} exam',
        color: 0xFFE5838C,
        page: '/exams',
      ),
  for (final project in projectsOf(data))
    if (project.deadline.isNotEmpty && !project.status.isParked)
      FixedDate(
        date: project.deadline,
        title: '${project.info.icon} ${project.name} deadline',
        color: project.info.color,
        page: '/projects',
      ),
  for (final job in data.jobs)
    if (job.interviewDate.isNotEmpty && !job.status.isClosed)
      FixedDate(
        date: job.interviewDate,
        title: '🎤 ${job.company} interview',
        color: JobStatus.interview.color,
        page: '/jobs',
      ),
  for (final uni in data.unis)
    if (uni.deadline.isNotEmpty && !uni.status.isDecided)
      FixedDate(
        date: uni.deadline,
        title: '🎓 ${uni.university} deadline',
        color: 0xFF9BB4F5,
        page: '/uni',
      ),
  if (data.money.loan case final loan
      when loan.left > 0 && loan.repaymentStart.isNotEmpty)
    FixedDate(
      date: loan.repaymentStart,
      title: '🏦 Loan repayment starts',
      color: 0xFFDDB273,
      page: '/money',
    ),
];

/// Everything from today on, across all months, the next one first. A plan
/// that repeats is in it once, on the next day it comes round.
List<UpcomingItem> upcomingOf(AppData data) {
  final today = data.today;
  final items = [
    for (final fixed in fixedDatesOf(data))
      if (fixed.date.compareTo(today) >= 0)
        UpcomingItem(date: fixed.date, fixed: fixed),
    for (final plan in data.events)
      if (nextDateOf(plan, today) case final date? when !plan.done)
        UpcomingItem(date: date, plan: plan),
  ];
  String order(UpcomingItem item) => '${item.date} ${item.plan?.time ?? ''}';
  return items..sort((a, b) => order(a).compareTo(order(b)));
}

/// The first day from [today] on that has [plan], or null when it is over.
String? nextDateOf(PlanEvent plan, String today) {
  if (plan.date.compareTo(today) >= 0) return plan.date;
  for (var i = 0; i < 7; i++) {
    final day = addDays(today, i);
    if (plan.repeat.contains(weekdayOf(day))) return day;
  }
  return null;
}

/// "every Mon, Thu", or empty for a plan that does not repeat.
String repeatText(PlanEvent plan) => switch (plan.repeat.length) {
  0 => '',
  7 => 'every day',
  _ =>
    'every ${[for (final (i, name) in weekdayNames.indexed)
      if (plan.repeat.contains(i)) name].join(', ')}',
};
