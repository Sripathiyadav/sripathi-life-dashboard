import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/exam.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/review_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'exam_details.dart';
import 'exams_view_model.dart';

/// All exams: days left, hours studied and hours needed per day.
class ExamsView extends ConsumerWidget {
  const ExamsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(examsViewModelProvider);
    final next = state.next;
    final days = state.daysToNext;
    final doneCount = state.exams.length - state.openExams.length;

    return AppPage(
      title: 'Exams',
      subtitle: 'Days left, hours studied and hours needed',
      action: const NotionButton(NotionLinks.exams),
      children: [
        StatsCard([
          Stat(
            'Next exam',
            days == null ? '–' : '$days',
            next != null && days != null
                ? '${days == 1 ? 'day' : 'days'} to ${next.name}'
                : state.allDone
                ? 'all done'
                : 'no date yet',
            onTap: next == null ? null : () => openExam(context, next.id),
          ),
          Stat(
            'Studied',
            '${numberText(state.hoursStudied)}h',
            'of ${numberText(state.hoursTarget)}h',
          ),
          Stat(
            'Needed',
            state.hoursNeeded == null
                ? '–'
                : '${state.hoursNeeded!.toStringAsFixed(1)}h',
            'a day in total',
          ),
        ]),
        PageColumns([
          PageColumn([
            AppCard(
              title: 'Subjects',
              end: '$doneCount of ${state.exams.length} done',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.l,
                children: [
                  for (final exam in state.exams)
                    _ExamLine(
                      exam: exam,
                      daysLeft: state.daysLeft(exam),
                      hoursPerDay: state.hoursPerDay(exam),
                    ),
                ],
              ),
            ),
          ], width: 1.618),
          PageColumn([
            AppCard(
              title: 'Active recall rules',
              child: RowList([for (final rule in _rules) ListRow(rule)]),
            ),
          ]),
        ]),
        const StarCard(
          'Saturn rewards the early starter. One past paper this week beats a '
          'full weekend of re-reading later.',
        ),
      ],
    );
  }

  static const _rules = [
    'Write from memory first, then check.',
    'Past papers before notes.',
    'Teach it out loud.',
    'Hardest subject first, while your brain is fresh.',
    'Avoid re-reading your notes.',
    'Avoid highlighting.',
  ];
}

class _ExamLine extends StatelessWidget {
  const _ExamLine({
    required this.exam,
    required this.daysLeft,
    required this.hoursPerDay,
  });

  final Exam exam;
  final int? daysLeft;
  final double? hoursPerDay;

  /// From here on the date is red.
  static const _soon = 7;

  @override
  Widget build(BuildContext context) {
    final daysLeft = this.daysLeft;
    final hoursPerDay = this.hoursPerDay;
    return ProgressLine(
      name: exam.name,
      percent: exam.done ? 100 : percentOf(exam.studyHours, exam.targetHours),
      end: exam.done
          ? 'Done'
          : '${numberText(exam.studyHours)} of '
                '${numberText(exam.targetHours)}h',
      sub: exam.done
          ? 'Exam done'
          : daysLeft == null
          ? 'No exam date yet'
          : '${fullDate(exam.date)}, ${deadlineLabel(daysLeft)}',
      subColor: !exam.done && (daysLeft == null || daysLeft <= _soon)
          ? AppColors.red
          : null,
      subEnd: exam.done
          ? ''
          : hoursPerDay != null
          ? '${hoursPerDay.toStringAsFixed(1)}h a day'
          : daysLeft == null
          ? 'Add the date'
          : '',
      subEndColor: hoursPerDay != null && hoursPerDay > criticalHours
          ? AppColors.red
          : null,
      onTap: () => openExam(context, exam.id),
    );
  }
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
