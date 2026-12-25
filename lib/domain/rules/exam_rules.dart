import 'dart:math' as math;

import '../catalogue/exams.dart';
import '../models/app_data.dart';
import '../models/exam.dart';
import 'dates.dart';

/// All exams with your edits.
List<Exam> examsOf(AppData data) => [
  for (final exam in examSubjects) exam.withEdits(data.exams[exam.id]),
];

/// Study hours needed per day to reach the target before the exam, rounded to
/// one decimal. Null when the exam is done, has no date, or is not ahead.
double? hoursPerDayNeeded(Exam exam, String today) {
  if (exam.done || exam.date.isEmpty) return null;
  final daysLeft = daysBetween(today, exam.date);
  if (daysLeft <= 0) return null;
  final hoursLeft = math.max(0, exam.targetHours - exam.studyHours);
  return double.parse((hoursLeft / daysLeft).toStringAsFixed(1));
}

/// Days until the next open exam, or null when none has a date ahead.
int? daysToNextExam(List<Exam> exams, String today) {
  final ahead = [
    for (final exam in exams)
      if (!exam.done && exam.date.isNotEmpty) daysBetween(today, exam.date),
  ].where((days) => days >= 0);
  return ahead.isEmpty ? null : ahead.reduce(math.min);
}
