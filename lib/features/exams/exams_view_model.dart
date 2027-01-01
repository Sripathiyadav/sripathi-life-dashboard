import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/exam.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/exam_rules.dart' as rules;
import '../../domain/rules/numbers.dart';

/// Everything the Exams page shows.
class ExamsState {
  const ExamsState(this.data);

  final AppData data;

  String get today => data.today;
  List<Exam> get exams => rules.examsOf(data);
  List<Exam> get openExams => [
    for (final e in exams)
      if (!e.done) e,
  ];

  num get hoursStudied => openExams.fold(0, (sum, e) => sum + e.studyHours);
  num get hoursTarget => openExams.fold(0, (sum, e) => sum + e.targetHours);

  Exam? get next => rules.nextExam(exams, today);
  int? get daysToNext => next == null ? null : daysLeft(next!);
  bool get allDone => openExams.isEmpty;

  /// Null when the exam is done or has no date.
  int? daysLeft(Exam exam) =>
      exam.done || exam.date.isEmpty ? null : daysBetween(today, exam.date);

  double? hoursPerDay(Exam exam) => rules.hoursPerDayNeeded(exam, today);

  /// Per day for all open exams together. Null when none has a date.
  double? get hoursNeeded {
    final each = [for (final exam in openExams) ?hoursPerDay(exam)];
    return each.isEmpty ? null : each.reduce((a, b) => a + b);
  }
}

final examsViewModelProvider =
    NotifierProvider.autoDispose<ExamsViewModel, ExamsState>(
      ExamsViewModel.new,
    );

class ExamsViewModel extends PageViewModel<ExamsState> {
  @override
  ExamsState stateFor(AppData data) => ExamsState(data);

  void toggleDone(Exam exam) =>
      _edit(exam, (edits) => edits.copyWith(done: !exam.done));

  void setName(Exam exam, String name) =>
      _edit(exam, (edits) => edits.copyWith(name: name));

  void setDate(Exam exam, String date) =>
      _edit(exam, (edits) => edits.copyWith(date: date));

  void setStudyHours(Exam exam, String text) =>
      _edit(exam, (e) => e.copyWith(studyHours: parseNumber(text) ?? 0));

  void setTargetHours(Exam exam, String text) =>
      _edit(exam, (e) => e.copyWith(targetHours: parseNumber(text) ?? 0));

  void setNotes(Exam exam, String notes) =>
      _edit(exam, (edits) => edits.copyWith(notes: notes));

  void _edit(Exam exam, ExamEdits Function(ExamEdits edits) change) => update(
    (data) => data.copyWith(
      exams: {
        ...data.exams,
        exam.id: change(data.exams[exam.id] ?? const ExamEdits()),
      },
    ),
  );
}
