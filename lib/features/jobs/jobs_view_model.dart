import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/job_application.dart';
import '../../domain/rules/dates.dart';

/// Everything the Jobs page shows.
class JobsState {
  const JobsState({required this.data, this.kind});

  final AppData data;

  /// Only this kind of job is listed, or all for null.
  final JobKind? kind;

  String get today => data.today;

  List<JobApplication> get _ofKind => [
    for (final job in data.jobs)
      if (kind == null || job.kind == kind) job,
  ];

  List<JobApplication> withStatus(JobStatus status) => [
    for (final job in _ofKind)
      if (job.status == status) job,
  ];

  /// What needs you first: an interview, then what is still to send.
  List<JobApplication> get jobs => [
    for (final status in const [
      JobStatus.interview,
      JobStatus.offer,
      JobStatus.saved,
      JobStatus.applied,
      JobStatus.rejected,
    ])
      ...withStatus(status),
  ];

  /// Days until the next interview, or null without one.
  int? get daysToInterview {
    final days = [
      for (final job in _ofKind)
        if (job.interviewDate.compareTo(today) >= 0)
          daysBetween(today, job.interviewDate),
    ]..sort();
    return days.firstOrNull;
  }

  int get interviews => withStatus(JobStatus.interview).length;
  int get waiting => withStatus(JobStatus.applied).length;
  int get sentThisWeek {
    final week = weekDays(today);
    return _ofKind.where((job) => week.contains(job.appliedOn)).length;
  }
}

final jobsViewModelProvider =
    NotifierProvider.autoDispose<JobsViewModel, JobsState>(JobsViewModel.new);

class JobsViewModel extends PageViewModel<JobsState> {
  JobKind? _kind;

  @override
  JobsState stateFor(AppData data) => JobsState(data: data, kind: _kind);

  void showKind(JobKind? kind) {
    _kind = kind;
    refresh();
  }

  /// Adds a company and returns its id, or null without a name.
  int? add(String company) {
    if (company.trim().isEmpty) return null;
    final job = JobApplication(
      id: newId(ref),
      company: company.trim(),
      kind: _kind ?? JobKind.werkstudent,
    );
    _update((jobs) => [job, ...jobs]);
    return job.id;
  }

  /// The day an application is sent fills itself in.
  void setStatus(JobApplication job, JobStatus status) => edit(
    job,
    (job) => job.copyWith(
      status: status,
      appliedOn: status == JobStatus.saved
          ? ''
          : job.appliedOn.isEmpty
          ? data.today
          : job.appliedOn,
    ),
  );

  void togglePrep(JobApplication job, PrepStep step) => edit(
    job,
    (job) => job.copyWith(
      prepDone: job.prepDone.contains(step.id)
          ? ({...job.prepDone}..remove(step.id))
          : {...job.prepDone, step.id},
    ),
  );

  void edit(
    JobApplication job,
    JobApplication Function(JobApplication job) change,
  ) =>
      _update((jobs) => [for (final j in jobs) j.id == job.id ? change(j) : j]);

  void delete(JobApplication job) => _update(
    (jobs) => [
      for (final j in jobs)
        if (j.id != job.id) j,
    ],
  );

  void _update(
    List<JobApplication> Function(List<JobApplication> jobs) change,
  ) => update((data) => data.copyWith(jobs: change(data.jobs)));
}
