import '../catalogue/projects.dart';
import '../models/app_data.dart';
import '../models/project.dart';
import 'dates.dart';

/// A project without an update for this many days is stale.
const staleAfterDays = 7;

/// A deadline this close is urgent.
const urgentWithinDays = 14;

/// All projects with your edits.
List<Project> projectsOf(AppData data) => [
  for (final info in projectInfos)
    Project(info, data.projects[info.id] ?? const ProjectProgress()),
];

bool isStale(Project project, String today) {
  final updated = project.progress.lastUpdated;
  if (updated == null || project.status.isParked) return false;
  return daysBetween(updated, today) >= staleAfterDays;
}

/// Days until the deadline, or null without a deadline that matters.
int? daysToDeadline(Project project, String today) =>
    project.deadline.isEmpty || project.status.isParked
    ? null
    : daysBetween(today, project.deadline);
