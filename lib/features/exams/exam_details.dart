import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/exam.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'exams_view_model.dart';

/// More than this many hours per day is critical.
const _criticalHours = 3;

/// Up to this many hours per day is easy to manage.
const _manageableHours = 2;

Color hoursPerDayColor(double hours) =>
    hours > _criticalHours ? AppColors.redLight : AppColors.amberLight;

/// The open part of an exam card. Every change is saved at once.
class ExamDetails extends StatelessWidget {
  const ExamDetails({
    super.key,
    required this.exam,
    required this.today,
    required this.hoursPerDay,
    required this.viewModel,
  });

  final Exam exam;
  final String today;
  final double? hoursPerDay;
  final ExamsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final hoursPerDay = this.hoursPerDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const Divider(color: AppColors.track),
        OutlinedButton.icon(
          onPressed: () => viewModel.toggleDone(exam),
          icon: Icon(exam.done ? Icons.refresh : Icons.check, size: 16),
          label: Text(exam.done ? 'Reopen this exam' : 'Mark exam as done'),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Labelled(
                label: 'Subject name',
                child: AppTextField(
                  name: 'Subject name',
                  initialValue: exam.name,
                  hint: 'e.g. ITSM',
                  onChanged: (text) => viewModel.setName(exam, text),
                ),
              ),
            ),
            Expanded(
              child: Labelled(
                label: 'Exam date',
                child: DateField(
                  name: 'Exam date',
                  value: exam.date,
                  today: today,
                  onChanged: (date) => viewModel.setDate(exam, date),
                ),
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Labelled(
                label: 'Hours studied',
                child: AppTextField(
                  name: 'Hours studied',
                  initialValue: '${exam.studyHours}',
                  numbersOnly: true,
                  onChanged: (text) => viewModel.setStudyHours(exam, text),
                ),
              ),
            ),
            Expanded(
              child: Labelled(
                label: 'Target hours',
                child: AppTextField(
                  name: 'Target hours',
                  initialValue: '${exam.targetHours}',
                  numbersOnly: true,
                  onChanged: (text) => viewModel.setTargetHours(exam, text),
                ),
              ),
            ),
          ],
        ),
        if (hoursPerDay != null) _HoursPerDayBox(hoursPerDay),
        Labelled(
          label: 'Notes / weak areas',
          child: AppTextField(
            name: 'Notes',
            initialValue: exam.notes,
            hint: 'Weak topics, what to focus on...',
            maxLines: 3,
            onChanged: (text) => viewModel.setNotes(exam, text),
          ),
        ),
        XpBar(
          current: exam.studyHours,
          max: exam.targetHours,
          color: AppColors.amber,
          unit: 'hours',
        ),
      ],
    );
  }
}

class _HoursPerDayBox extends StatelessWidget {
  const _HoursPerDayBox(this.hours);

  final double hours;

  @override
  Widget build(BuildContext context) {
    final critical = hours > _criticalHours;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: critical ? AppColors.redBackground : AppColors.amberBackground,
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Column(
        spacing: 4,
        children: [
          Text(
            '${hours.toStringAsFixed(1)}h',
            style: AppText.number.copyWith(
              fontSize: 30,
              color: hoursPerDayColor(hours),
            ),
          ),
          const Text('per day needed to hit target', style: AppText.small),
          if (critical)
            Text(
              '⚠️ Critical — start immediately or increase daily sessions',
              textAlign: TextAlign.center,
              style: AppText.small.copyWith(color: AppColors.redLight),
            ),
          if (hours <= _manageableHours)
            Text(
              '✅ Manageable — stay consistent',
              style: AppText.small.copyWith(color: AppColors.greenLight),
            ),
        ],
      ),
    );
  }
}
