import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/exam.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'exam_details.dart';
import 'exams_view_model.dart';

/// All exams: days left, hours studied and hours needed per day.
class ExamsView extends ConsumerWidget {
  const ExamsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(examsViewModelProvider);
    final daysToNext = state.daysToNext;
    final next = state.next;

    return AppPage(
      title: 'Exam War Room',
      subtitle:
          '${state.exams.map((e) => e.name).join(' · ')}'
          ' — Winter exams 2027',
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          Spot.small(
            NumberWidget(
              title: next == null ? 'Next exam' : 'Next: ${next.name}',
              value: daysToNext?.toString() ?? (state.allDone ? '–' : '?'),
              caption: state.noDates ? '⚠️ set dates' : 'days left',
              captionColor: state.noDates ? AppColors.redLight : null,
              color: _urgencyColor(daysToNext),
              onTap: next == null ? null : () => openExam(context, next.id),
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Studied',
              value: '${state.hoursStudied}h',
              caption:
                  'of ${state.hoursTarget}h, '
                  '${percentOf(state.hoursStudied, state.hoursTarget)}%\n'
                  '${state.hoursLeft}h to go',
              color: AppColors.greenLight,
            ),
          ),
          for (final exam in state.exams)
            Spot.medium(
              _ExamWidget(
                exam: exam,
                daysLeft: state.daysLeft(exam),
                hoursPerDay: state.hoursPerDay(exam),
                onTap: () => openExam(context, exam.id),
              ),
            ),
          if (state.noDates)
            Spot.medium(
              HomeWidget(
                title: '⚠️ No exam dates set',
                titleColor: AppColors.redLight,
                tint: AppColors.red.withValues(alpha: 0.16),
                child: const GlanceText(
                  'Check your university portal TODAY. Tap each subject to add '
                  "the date. The daily hours calculator won't work without it.",
                ),
              ),
            ),
          const Spot.large(_RecallRulesWidget()),
          const Spot.medium(
            HomeWidget(
              title: '✨ Stars',
              child: GlanceText(
                'Saturn rewards the early starter. One past paper this week '
                'beats a full weekend of re-reading later.',
              ),
            ),
          ),
        ]),
        const NotionLink(
          url: NotionLinks.exams,
          label: 'Open Exam War Room in Notion',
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

class _ExamWidget extends StatelessWidget {
  const _ExamWidget({
    required this.exam,
    required this.daysLeft,
    required this.hoursPerDay,
    required this.onTap,
  });

  final Exam exam;
  final int? daysLeft;
  final double? hoursPerDay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final percent = percentOf(exam.studyHours, exam.targetHours);
    final daysLeft = this.daysLeft;
    final hoursPerDay = this.hoursPerDay;
    return ItemWidget(
      onTap: onTap,
      faded: exam.done,
      leading: ProgressRing(
        percent: exam.done ? 100 : percent,
        done: exam.done,
        color: exam.done || percent >= 80
            ? AppColors.green
            : percent >= 40
            ? AppColors.amber
            : AppColors.red,
      ),
      title: exam.name,
      lines: [
        ('${exam.studyHours}h / ${exam.targetHours}h', null),
        if (exam.done)
          ('Exam done', AppColors.greenLight)
        else if (daysLeft == null)
          ('⚠️ No exam date', AppColors.redLight)
        else
          (
            '${fullDate(exam.date)} · ${deadlineLabel(daysLeft)}',
            daysLeft <= 7 ? AppColors.redLight : AppColors.amberLight,
          ),
        if (hoursPerDay != null)
          (
            '${hoursPerDay.toStringAsFixed(1)}h/day needed',
            hoursPerDayColor(hoursPerDay),
          ),
      ],
    );
  }
}

class _RecallRulesWidget extends StatelessWidget {
  const _RecallRulesWidget();

  static const _rules = [
    '❌ Highlighting = passive. Zero retention.',
    '❌ Re-reading notes = false familiarity.',
    '✅ Write concepts from memory first, then check.',
    '✅ Feynman technique — teach it out loud.',
    '✅ Past papers > notes. Always.',
    '✅ Hardest subject first when brain is fresh.',
  ];

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: 'Active recall rules',
    child: GlanceText(_rules.join('\n\n')),
  );
}

/// Shows one exam.
void openExam(BuildContext context, String id) => openSheet(context, (_, ref) {
  final state = ref.watch(examsViewModelProvider);
  final exam = state.exams.firstWhere((exam) => exam.id == id);
  return SheetContent(
    title: exam.name,
    child: ExamDetails(
      exam: exam,
      today: state.today,
      hoursPerDay: state.hoursPerDay(exam),
      viewModel: ref.read(examsViewModelProvider.notifier),
    ),
  );
});
