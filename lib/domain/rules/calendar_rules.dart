import '../catalogue/projects.dart';
import '../models/app_data.dart';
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

/// Open exams and project deadlines, which are edited on their own pages.
List<FixedDate> fixedDatesOf(AppData data) => [
  for (final exam in examsOf(data))
    if (exam.date.isNotEmpty && !exam.done)
      FixedDate(
        date: exam.date,
        title: '📚 ${exam.name} exam',
        color: 0xFFE5838C,
      ),
  for (final project in projectsOf(data))
    if (project.info.id != examsProjectId &&
        project.deadline.isNotEmpty &&
        !project.status.isParked)
      FixedDate(
        date: project.deadline,
        title: '${project.info.icon} ${project.info.label} deadline',
        color: project.info.color,
      ),
];
