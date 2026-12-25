import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/exam.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/open_close_header.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'exam_details.dart';
import 'exams_view_model.dart';

/// All exams: days left, hours studied and hours needed per day.
class ExamsView extends ConsumerWidget {
  const ExamsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(examsViewModelProvider);
    final viewModel = ref.read(examsViewModelProvider.notifier);
    final daysToNext = state.daysToNext;

    return AppPage(
      title: 'Exam War Room',
      subtitle:
          '${state.exams.map((e) => e.name).join(' · ')}'
          ' — Winter exams 2027',
      firstColumn: [
        EqualRow(
          children: [
            NumberCard(
              value: daysToNext?.toString() ?? (state.allDone ? '–' : '?'),
              caption: state.next == null
                  ? 'days to next'
                  : 'days to ${state.next!.name}',
              color: _urgencyColor(daysToNext),
              warning: state.noDates ? '⚠️ set dates' : null,
            ),
            NumberCard(
              value: '${state.hoursStudied}h',
              caption: 'logged',
              color: AppColors.greenLight,
            ),
            NumberCard(
              value: '${state.hoursLeft}h',
              caption: 'remaining',
              color: AppColors.textMuted,
            ),
          ],
        ),
        AppCard(
          child: Column(
            spacing: 4,
            children: [
              SpacedText(
                'Overall progress',
                '${state.hoursStudied}h / ${state.hoursTarget}h',
              ),
              ProgressBar(
                percent: percentOf(state.hoursStudied, state.hoursTarget),
                color: AppColors.amber,
              ),
            ],
          ),
        ),
        if (state.noDates) const _NoDatesCard(),
        for (final exam in state.exams)
          _ExamCard(
            exam: exam,
            daysLeft: state.daysLeft(exam),
            hoursPerDay: state.hoursPerDay(exam),
            isOpen: state.isOpen(exam),
            onToggle: () => viewModel.toggleOpen(exam),
            details: ExamDetails(
              exam: exam,
              today: state.today,
              hoursPerDay: state.hoursPerDay(exam),
              viewModel: viewModel,
            ),
          ),
      ],
      secondColumn: [
        const _RecallRulesCard(),
        const NotionLink(
          url: NotionLinks.exams,
          label: 'Open Exam War Room in Notion',
        ),
        const AstroNote(
          'Saturn rewards the early starter. One past paper this week beats a '
          'full weekend of re-reading later.',
        ),
      ],
    );
  }

  static Color _urgencyColor(int? days) {
    if (days == null) return AppColors.textFaint;
    if (days <= 7) return AppColors.redLight;
    if (days <= 14) return AppColors.amberLight;
    return AppColors.greenLight;
  }
}

class _NoDatesCard extends StatelessWidget {
  const _NoDatesCard();

  @override
  Widget build(BuildContext context) => AppCard(
    lineColor: AppColors.red.withValues(alpha: 0.5),
    tint: AppColors.redBackground,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          '⚠️ No exam dates set',
          style: AppText.strong.copyWith(color: AppColors.redLight),
        ),
        Text(
          'Check your university portal TODAY. Tap each subject below to '
          "add the date. The daily hours calculator won't work without it.",
          style: AppText.small.copyWith(color: AppColors.textMuted),
        ),
      ],
    ),
  );
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.exam,
    required this.daysLeft,
    required this.hoursPerDay,
    required this.isOpen,
    required this.onToggle,
    required this.details,
  });

  final Exam exam;
  final int? daysLeft;
  final double? hoursPerDay;
  final bool isOpen;
  final VoidCallback onToggle;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    final percent = percentOf(exam.studyHours, exam.targetHours);
    final daysLeft = this.daysLeft;
    final hoursPerDay = this.hoursPerDay;
    return AppCard(
      faded: exam.done,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          OpenCloseHeader(
            isOpen: isOpen,
            onTap: onToggle,
            leading: ProgressRing(
              percent: exam.done ? 100 : percent,
              done: exam.done,
              color: exam.done || percent >= 80
                  ? AppColors.green
                  : percent >= 40
                  ? AppColors.amber
                  : AppColors.red,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(exam.name, style: AppText.strong),
                Text.rich(
                  TextSpan(
                    text: '${exam.studyHours}h / ${exam.targetHours}h',
                    children: [
                      if (daysLeft != null)
                        TextSpan(
                          text: '  · ${deadlineLabel(daysLeft)}',
                          style: TextStyle(
                            color: daysLeft <= 7
                                ? AppColors.redLight
                                : AppColors.amberLight,
                          ),
                        ),
                    ],
                  ),
                  style: AppText.small,
                ),
                if (hoursPerDay != null)
                  Text(
                    '${hoursPerDay.toStringAsFixed(1)}h/day needed',
                    style: AppText.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: hoursPerDayColor(hoursPerDay),
                    ),
                  ),
                if (exam.done)
                  Text(
                    'Exam done',
                    style: AppText.small.copyWith(color: AppColors.greenLight),
                  )
                else if (exam.date.isEmpty)
                  Text(
                    '⚠️ No exam date',
                    style: AppText.small.copyWith(color: AppColors.redLight),
                  ),
              ],
            ),
          ),
          if (isOpen) details,
        ],
      ),
    );
  }
}

class _RecallRulesCard extends StatelessWidget {
  const _RecallRulesCard();

  static const _dont = [
    'Highlighting = passive. Zero retention.',
    'Re-reading notes = false familiarity.',
  ];
  static const _do = [
    'Write concepts from memory first, then check.',
    'Feynman technique — teach it out loud.',
    'Past papers > notes. Always.',
    'Hardest subject first when brain is fresh.',
  ];

  @override
  Widget build(BuildContext context) => AppCard(
    label: 'Active recall rules',
    barColor: AppColors.red,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        for (final rule in _dont) Text('❌ $rule', style: AppText.small),
        for (final rule in _do)
          Text(
            '✅ $rule',
            style: AppText.small.copyWith(color: AppColors.greenLight),
          ),
      ],
    ),
  );
}
