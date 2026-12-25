enum ProjectStatus {
  notStarted('🔴 Not started', 0xFFE24B4A),
  inProgress('🟡 In progress', 0xFFBA7517),
  onTrack('🟢 On track', 0xFF639922),
  paused('⏸️ Paused', 0xFF777777),
  done('✅ Done', 0xFF7F77DD);

  const ProjectStatus(this.label, this.color);

  /// Also what is saved, so changing a label loses that status in old data.
  final String label;
  final int color;

  /// Parked projects get no deadline or stale warnings.
  bool get isParked => this == paused || this == done;
}

/// The fixed part of a project, listed in `domain/catalogue/projects.dart`.
class ProjectInfo {
  const ProjectInfo({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.weeklyTarget,
    required this.note,
    this.deadline = '',
    this.percent = 0,
  });

  final String id;
  final String label;
  final String icon;
  final int color;
  final String weeklyTarget;
  final String note;

  /// `YYYY-MM-DD`, or empty for no deadline.
  final String deadline;
  final int percent;
}

/// The part of a project you edit in the app. Null means "not changed yet".
class ProjectProgress {
  const ProjectProgress({
    this.percent,
    this.status,
    this.deadline,
    this.nextAction = '',
    this.notes = '',
    this.lastUpdated,
  });

  final int? percent;
  final ProjectStatus? status;
  final String? deadline;
  final String nextAction;
  final String notes;

  /// `YYYY-MM-DD` of the last edit.
  final String? lastUpdated;

  ProjectProgress copyWith({
    int? percent,
    ProjectStatus? status,
    String? deadline,
    String? nextAction,
    String? notes,
    String? lastUpdated,
  }) => ProjectProgress(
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

  int get percent => progress.percent ?? info.percent;
  ProjectStatus get status => progress.status ?? ProjectStatus.notStarted;
  String get deadline => progress.deadline ?? info.deadline;
}
