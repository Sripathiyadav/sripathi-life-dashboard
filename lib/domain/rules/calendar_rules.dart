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

/// Open exams, deadlines and interviews, which are edited on their own pages.
List<FixedDate> fixedDatesOf(AppData data) => [
  for (final exam in examsOf(data))
    if (exam.date.isNotEmpty && !exam.done)
      FixedDate(
        date: exam.date,
        title: '📚 ${exam.name} exam',
        color: 0xFFE5838C,
      ),
  for (final project in projectsOf(data))
    if (project.deadline.isNotEmpty && !project.status.isParked)
      FixedDate(
        date: project.deadline,
        title: '${project.info.icon} ${project.name} deadline',
        color: project.info.color,
      ),
  for (final job in data.jobs)
    if (job.interviewDate.isNotEmpty && !job.status.isClosed)
      FixedDate(
        date: job.interviewDate,
        title: '🎤 ${job.company} interview',
        color: JobStatus.interview.color,
      ),
  for (final uni in data.unis)
    if (uni.deadline.isNotEmpty && !uni.status.isDecided)
      FixedDate(
        date: uni.deadline,
        title: '🎓 ${uni.university} deadline',
        color: 0xFF9BB4F5,
      ),
];
