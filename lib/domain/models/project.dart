import 'tone.dart';

enum ProjectStatus {
  notStarted('🔴 Not started', 'Not started', Tone.neutral),
  inProgress('🟡 In progress', 'In progress', Tone.active),
  onTrack('🟢 On track', 'On track', Tone.good),
  paused('⏸️ Paused', 'Paused', Tone.neutral),
  done('✅ Done', 'Done', Tone.good);

  const ProjectStatus(this.saved, this.label, this.tone);

  /// What is saved. Never change it, or old data loses that status.
  final String saved;

  /// What the screens show.
  final String label;
  final Tone tone;

  /// Parked projects get no deadline or stale warnings.
  bool get isParked => this == paused || this == done;
}

/// The fixed part of a project, listed in `domain/catalogue/projects.dart`.
class ProjectInfo {
  const ProjectInfo({
    required this.id,
    required this.label,
    required this.weeklyTarget,
    required this.note,
    this.deadline = '',
    this.percent = 0,
    this.isRetired = false,
  });

  final String id;
  final String label;
  final String weeklyTarget;
  final String note;

  /// `YYYY-MM-DD`, or empty for no deadline.
  final String deadline;
  final int percent;

  /// No longer on the board. What you wrote about it stays readable.
  final bool isRetired;
}

/// The part of a project you edit in the app. Null means "not changed yet".
class ProjectProgress {
  const ProjectProgress({
    this.name,
    this.percent,
    this.status,
    this.deadline,
    this.nextAction = '',
    this.notes = '',
    this.lastUpdated,
  });

  final String? name;
  final int? percent;
  final ProjectStatus? status;
  final String? deadline;
  final String nextAction;
  final String notes;

  /// `YYYY-MM-DD` of the last edit.
  final String? lastUpdated;

  ProjectProgress copyWith({
    String? name,
    int? percent,
    ProjectStatus? status,
    String? deadline,
    String? nextAction,
    String? notes,
    String? lastUpdated,
  }) => ProjectProgress(
    name: name ?? this.name,
    percent: percent ?? this.percent,
    status: status ?? this.status,
    deadline: deadline ?? this.deadline,
    nextAction: nextAction ?? this.nextAction,
    notes: notes ?? this.notes,
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );
}

/// A project as the screens show it: the fixed part plus your edits.
class Project {
  const Project(this.info, this.progress);

  final ProjectInfo info;
  final ProjectProgress progress;

  /// Your own name for it. An empty name falls back to the listed one.
  String get name =>
      (progress.name ?? '').trim().isEmpty ? info.label : progress.name!;
  int get percent => progress.percent ?? info.percent;
  ProjectStatus get status => progress.status ?? ProjectStatus.notStarted;
  String get deadline => progress.deadline ?? info.deadline;
}
