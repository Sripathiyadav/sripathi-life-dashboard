import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/interview_prep.dart';
import '../../domain/models/job_application.dart';
import '../../shared/widgets/form_widgets.dart';
import 'jobs_view_model.dart';

/// The open part of an application. Every change is saved at once.
class JobDetails extends StatelessWidget {
  const JobDetails({
    super.key,
    required this.job,
    required this.today,
    required this.viewModel,
  });

  final JobApplication job;
  final String today;
  final JobsViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      const Divider(color: AppColors.track),
      Labelled(
        label: 'Status',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in JobStatus.values)
              ChoicePill(
                text: status.label,
                color: Color(status.color),
                selected: status == job.status,
                onTap: () => viewModel.setStatus(job, status),
              ),
          ],
        ),
      ),
      Labelled(
        label: 'Kind',
        child: Wrap(
          spacing: 8,
          children: [
            for (final kind in JobKind.values)
              ChoicePill(
                text: kind.label,
                selected: kind == job.kind,
                onTap: () =>
                    viewModel.edit(job, (job) => job.copyWith(kind: kind)),
              ),
          ],
        ),
      ),
      _field(
        'Company',
        job.company,
        (job, text) => text.trim().isEmpty ? job : job.copyWith(company: text),
      ),
      _field('Role', job.role, (job, text) => job.copyWith(role: text)),
      Row(
        spacing: 8,
        children: [
          Expanded(
            child: Labelled(
              label: 'Applied on',
              child: DateField(
                name: 'Applied on',
                value: job.appliedOn,
                today: today,
                onChanged: (date) =>
                    viewModel.edit(job, (job) => job.copyWith(appliedOn: date)),
              ),
            ),
          ),
          Expanded(
            child: Labelled(
              label: 'Interview',
              child: DateField(
                name: 'Interview',
                value: job.interviewDate,
                today: today,
                onChanged: (date) => viewModel.edit(
                  job,
                  (job) => job.copyWith(interviewDate: date),
                ),
              ),
            ),
          ),
        ],
      ),
      _field('Link', job.link, (job, text) => job.copyWith(link: text)),
      if (_webAddress(job.link) case final address?)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => launchUrl(address),
            child: const Text('Open the job ad'),
          ),
        ),
      _field(
        'Notes',
        job.notes,
        (job, text) => job.copyWith(notes: text),
        hint: 'Contact, salary, what they asked, next step...',
        maxLines: 3,
      ),
      Labelled(
        label:
            'Interview prep · ${job.prepDone.length}/${interviewPrep.length}',
        child: Column(
          children: [
            for (final step in interviewPrep)
              CheckboxListTile(
                value: job.prepDone.contains(step.id),
                onChanged: (_) => viewModel.togglePrep(job, step),
                title: Text(step.text, style: AppText.small),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () async {
            if (await confirmDelete(context, 'Delete "${job.company}"?')) {
              viewModel.delete(job);
            }
          },
          style: TextButton.styleFrom(foregroundColor: AppColors.redLight),
          child: const Text('Delete'),
        ),
      ),
    ],
  );

  Widget _field(
    String label,
    String value,
    JobApplication Function(JobApplication job, String text) change, {
    String? hint,
    int maxLines = 1,
  }) => Labelled(
    label: label,
    child: AppTextField(
      name: label,
      initialValue: value,
      hint: hint,
      maxLines: maxLines,
      onChanged: (text) => viewModel.edit(job, (job) => change(job, text)),
    ),
  );

  /// Only web pages are opened. "https://" may be left out.
  static Uri? _webAddress(String link) {
    final text = link.trim();
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    final isWeb = uri != null && ['http', 'https'].contains(uri.scheme);
    return isWeb && uri.host.contains('.') ? uri : null;
  }
}
