import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/interview_prep.dart';
import '../../domain/models/job_application.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/open_close_header.dart';
import '../../shared/widgets/progress_widgets.dart';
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
      firstColumn: [
        EqualRow(
          children: [
            NumberCard(
              value: '${state.sentThisWeek}',
              caption: 'sent this week',
              color: AppColors.accentLight,
            ),
            NumberCard(
              value: '${state.waiting}',
              caption: 'waiting',
              color: AppColors.textSoft,
            ),
            NumberCard(
              value: '${state.interviews}',
              caption: 'interviews',
              color: AppColors.amberLight,
            ),
          ],
        ),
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
        QuickAddField(hint: 'Add a company...', onAdd: viewModel.add),
        if (state.isEmpty)
          const EmptyState(
            emoji: '💼',
            title: 'No companies yet',
            subtitle: 'What you add stays in this browser',
          ),
        for (final status in JobStatus.values)
          if (state.withStatus(status) case final jobs when jobs.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text('${status.label} (${jobs.length})', style: AppText.label),
                for (final job in jobs)
                  _JobCard(
                    key: ValueKey(job.id),
                    job: job,
                    isOpen: state.isOpen(job),
                    onToggle: () => viewModel.toggleOpen(job),
                    details: JobDetails(
                      job: job,
                      today: state.today,
                      viewModel: viewModel,
                    ),
                  ),
              ],
            ),
      ],
      secondColumn: [
        AppCard(
          label: '🎤 Practise out loud',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final question in practiceQuestions)
                Text('• $question', style: AppText.body),
              const Text(
                'Each company has its own prep list when you open it.',
                style: AppText.small,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    super.key,
    required this.job,
    required this.isOpen,
    required this.onToggle,
    required this.details,
  });

  final JobApplication job;
  final bool isOpen;
  final VoidCallback onToggle;
  final Widget details;

  @override
  Widget build(BuildContext context) => AppCard(
    faded: job.status.isClosed && !isOpen,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        OpenCloseHeader(
          isOpen: isOpen,
          onTap: onToggle,
          leading: ProgressRing(
            percent: percentOf(job.prepDone.length, interviewPrep.length),
            done: job.prepDone.length == interviewPrep.length,
            color: Color(job.status.color),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(job.company, style: AppText.strong),
              Text(
                [
                  if (job.role.isNotEmpty) job.role,
                  job.kind.label,
                  if (job.appliedOn.isNotEmpty)
                    'sent ${shortDate(job.appliedOn)}',
                ].join(' · '),
                style: AppText.small,
              ),
              if (job.interviewDate.isNotEmpty)
                Text(
                  '🎤 ${longDate(job.interviewDate)}',
                  style: AppText.small.copyWith(color: AppColors.amberLight),
                ),
            ],
          ),
        ),
        if (isOpen) details,
      ],
    ),
  );
}
