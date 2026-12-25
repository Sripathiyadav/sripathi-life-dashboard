import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/project.dart';
import '../../domain/rules/project_rules.dart' as rules;

/// Everything the Projects page shows.
class ProjectsState {
  const ProjectsState({required this.data, this.openId});

  final AppData data;

  /// The project whose details are open, or null.
  final String? openId;

  String get today => data.today;
  List<Project> get projects => rules.projectsOf(data);
  List<Project> get earlier => rules.earlierProjectsOf(data);
  bool isOpen(Project project) => project.info.id == openId;
  bool isStale(Project project) => rules.isStale(project, today);
  int? daysLeft(Project project) => rules.daysToDeadline(project, today);
  bool isUrgent(Project project) {
    final days = daysLeft(project);
    return days != null && days <= rules.urgentWithinDays;
  }
}

final projectsViewModelProvider =
    NotifierProvider.autoDispose<ProjectsViewModel, ProjectsState>(
      ProjectsViewModel.new,
    );

class ProjectsViewModel extends PageViewModel<ProjectsState> {
  String? _openId;

  @override
  ProjectsState stateFor(AppData data) =>
      ProjectsState(data: data, openId: _openId);

  /// Opens the details of a project, or closes them again.
  void toggleOpen(Project project) {
    _openId = _openId == project.info.id ? null : project.info.id;
    refresh();
  }

  /// An empty name brings the listed one back.
  void setName(Project project, String name) =>
      _edit(project, (p) => p.copyWith(name: name));

  void setPercent(Project project, int percent) =>
      _edit(project, (p) => p.copyWith(percent: percent));

  void setStatus(Project project, ProjectStatus status) =>
      _edit(project, (p) => p.copyWith(status: status));

  void setDeadline(Project project, String deadline) =>
      _edit(project, (p) => p.copyWith(deadline: deadline));

  void setNextAction(Project project, String text) =>
      _edit(project, (p) => p.copyWith(nextAction: text));

  void setNotes(Project project, String text) =>
      _edit(project, (p) => p.copyWith(notes: text));

  /// Every edit also counts as today's update, so the project is not stale.
  void _edit(
    Project project,
    ProjectProgress Function(ProjectProgress progress) change,
  ) {
    final id = project.info.id;
    update((data) {
      final progress = data.projects[id] ?? const ProjectProgress();
      return data.copyWith(
        projects: {
          ...data.projects,
          id: change(progress).copyWith(lastUpdated: data.today),
        },
      );
    });
  }
}
