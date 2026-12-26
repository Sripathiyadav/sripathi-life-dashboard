import '../catalogue/projects.dart';
import '../models/app_data.dart';
import '../models/project.dart';
import 'dates.dart';

/// A project without an update for this many days is stale.
const staleAfterDays = 7;

/// A deadline this close is urgent.
const urgentWithinDays = 14;

/// The projects on the board, with your edits.
List<Project> projectsOf(AppData data) => [
  for (final info in projectInfos)
    if (!info.isRetired)
      Project(info, data.projects[info.id] ?? const ProjectProgress()),
];

/// Projects that left the board after you worked on them.
List<Project> earlierProjectsOf(AppData data) => [
  for (final info in projectInfos)
    if (data.projects[info.id] case final progress? when info.isRetired)
      Project(info, progress),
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
