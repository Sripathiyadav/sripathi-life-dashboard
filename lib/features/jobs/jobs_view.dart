import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/interview_prep.dart';
import '../../domain/models/job_application.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/progress_widgets.dart';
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

    return AppPage(
      title: 'Jobs',
      subtitle: 'Companies · applications · interview prep',
      fillsWidth: true,
      firstColumn: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in [null, ...JobKind.values])
              ChoicePill(
                text: kind?.label ?? 'All',
                selected: state.kind == kind,
                onTap: () => viewModel.showKind(kind),
              ),
          ],
        ),
        WidgetGrid([
          Spot.medium(
            AddWidget(
              title: '💼 New company',
              text: 'Type the name, then fill in the details.',
              hint: 'Add a company...',
              onAdd: (name) {
                final id = viewModel.add(name);
                if (id != null) openJob(context, id);
              },
            ),
          ),
          Spot.small(
            NumberWidget(
              title: '📤 Sent',
              value: '${state.sentThisWeek}',
              caption: 'this week · ${state.waiting} waiting for an answer',
              color: AppColors.accentLight,
            ),
          ),
          Spot.small(
            NumberWidget(
              title: '🎤 Interviews',
              value: '${state.interviews}',
              color: AppColors.amberLight,
            ),
          ),
          for (final status in JobStatus.values)
            for (final job in state.withStatus(status))
              Spot.medium(
                _JobWidget(
                  key: ValueKey(job.id),
                  job: job,
                  onTap: () => openJob(context, job.id),
                ),
              ),
          Spot.large(
            HomeWidget(
              title: '🎤 Practise out loud',
              child: GlanceText(
                [for (final question in practiceQuestions) '• $question']
                    .join('\n\n'),
              ),
            ),
          ),
        ]),
      ],
    );
  }
}

class _JobWidget extends StatelessWidget {
  const _JobWidget({super.key, required this.job, required this.onTap});

  final JobApplication job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ItemWidget(
    onTap: onTap,
    faded: job.status.isClosed,
    leading: ProgressRing(
      percent: percentOf(job.prepDone.length, interviewPrep.length),
      done: job.prepDone.length == interviewPrep.length,
      color: Color(job.status.color),
    ),
    title: job.company,
    lines: [
      (job.status.label, Color(job.status.color)),
      ([if (job.role.isNotEmpty) job.role, job.kind.label].join(' · '), null),
      if (job.interviewDate.isNotEmpty)
        ('Interview ${longDate(job.interviewDate)}', AppColors.amberLight)
      else if (job.appliedOn.isNotEmpty)
        ('sent ${shortDate(job.appliedOn)}', null),
    ],
  );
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
