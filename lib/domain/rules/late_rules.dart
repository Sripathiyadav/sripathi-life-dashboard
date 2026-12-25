import '../models/app_data.dart';
import '../models/plan_event.dart';
import '../models/project.dart';
import 'project_rules.dart';

/// Projects past their deadline, the latest first. Parked ones never count.
List<Project> lateProjectsOf(AppData data) {
  int daysLeft(Project project) => daysToDeadline(project, data.today) ?? 0;
  return [
    for (final project in projectsOf(data))
      if (daysLeft(project) < 0) project,
  ]..sort((a, b) => daysLeft(a).compareTo(daysLeft(b)));
}

/// Plans from an earlier day that were not ticked off, the oldest first.
/// Repeating plans never count: they simply come round again.
List<PlanEvent> missedPlansOf(AppData data) => [
  for (final plan in data.events)
    if (plan.repeat.isEmpty &&
        !plan.done &&
        plan.date.compareTo(data.today) < 0)
      plan,
]..sort((a, b) => '${a.date} ${a.time}'.compareTo('${b.date} ${b.time}'));
