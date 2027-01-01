import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/interview_prep.dart';
import '../../domain/models/job_application.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'job_details.dart';
import 'jobs_view_model.dart';

/// Companies, where each application is, and the interview prep.
class JobsView extends ConsumerWidget {
  const JobsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(jobsViewModelProvider);
    final viewModel = ref.read(jobsViewModelProvider.notifier);

    final jobs = state.jobs;
    return AppPage(
      title: 'Jobs',
      subtitle: 'Companies, applications and interview prep',
      children: [
        PillGroup<JobKind?>(
          options: {
            null: 'All',
            for (final kind in JobKind.values) kind: kind.label,
          },
          selected: state.kind,
          onSelect: viewModel.showKind,
        ),
        StatsCard([
          Stat('Sent', '${state.sentThisWeek}', 'this week'),
          Stat('Waiting', '${state.waiting}', 'for an answer'),
          Stat('Interviews', '${state.interviews}', _nextInterview(state)),
        ]),
        PageColumns([
          PageColumn([
            AppCard(
              title: 'Applications',
              end: jobs.isEmpty
                  ? ''
                  : '${jobs.length} '
                        '${jobs.length == 1 ? 'company' : 'companies'}',
              onAdd: () => openAddSheet(
                context,
                title: 'Add a company',
                hint: 'Name of the company',
                note: 'Then fill in the details.',
                onAdd: (name) {
                  final id = viewModel.add(name);
                  if (id != null) openJob(context, id);
                },
              ),
              addLabel: 'Add a company',
              child: _Applications(jobs),
            ),
          ], width: 2.618),
          PageColumn([
            AppCard(
              title: 'Practise out loud',
              child: RowList([
                for (final question in practiceQuestions) ListRow(question),
              ]),
            ),
          ]),
        ]),
      ],
    );
  }

  static String _nextInterview(JobsState state) {
    final days = state.daysToInterview;
    return days == null ? 'none planned' : daysAheadText(days);
  }
}

/// A table on a wide screen, and a list on a phone.
class _Applications extends StatelessWidget {
  const _Applications(this.jobs);

  final List<JobApplication> jobs;

  static String _date(JobApplication job) => job.interviewDate.isNotEmpty
      ? shortDate(job.interviewDate)
      : job.appliedOn.isNotEmpty
      ? 'Sent ${shortDate(job.appliedOn)}'
      : 'Not sent yet';

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return const EmptyText(
        'No company yet. Add one you want to work for, and keep its status, '
        'dates and prep here.',
      );
    }
    if (!AppPage.isWide(context)) {
      return RowList([
        for (final job in jobs)
          ListRow(
            job.company,
            sub: [
              if (job.role.isNotEmpty) job.role else job.kind.label,
              _date(job),
            ].join(', '),
            end: job.status.label,
            endColor: toneColor(job.status.tone),
            onTap: () => openJob(context, job.id),
          ),
      ]);
    }
    return AppTable(
      columns: const {
        'Company': 5,
        'Role': 5,
        'Kind': 4,
        'Status': 4,
        'Date': 4,
        'Prep done': 3,
      },
      rows: [
        for (final job in jobs)
          [
            (job.company, null),
            (job.role, null),
            (job.kind.label, null),
            (job.status.label, toneColor(job.status.tone)),
            (_date(job), null),
            ('${job.prepDone.length} of ${interviewPrep.length}', null),
          ],
      ],
      onTap: (i) => openJob(context, jobs[i].id),
    );
  }
}

/// Shows one application.
void openJob(BuildContext context, int id) => openSheet(context, (_, ref) {
  final state = ref.watch(jobsViewModelProvider);
  final job = state.data.jobs.where((job) => job.id == id).firstOrNull;
  return job == null
      ? null
      : SheetContent(
          title: job.company,
          child: JobDetails(
            job: job,
            today: state.today,
            viewModel: ref.read(jobsViewModelProvider.notifier),
          ),
        );
});
