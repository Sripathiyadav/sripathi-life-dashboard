/// One exam subject.
class Exam {
  const Exam({
    required this.id,
    required this.name,
    this.date = '',
    this.studyHours = 0,
    this.targetHours = 25,
    this.notes = '',
    this.done = false,
  });

  final String id;
  final String name;

  /// `YYYY-MM-DD`, or empty while the date is unknown.
  final String date;
  final num studyHours;
  final num targetHours;
  final String notes;
  final bool done;

  /// This exam with your edits on top.
  Exam withEdits(ExamEdits? edits) => edits == null
      ? this
      : Exam(
          id: id,
          name: edits.name ?? name,
          date: edits.date ?? date,
          studyHours: edits.studyHours ?? studyHours,
          // A target of 0 makes no sense, so it falls back to the default.
          targetHours: (edits.targetHours ?? 0) > 0
              ? edits.targetHours!
              : targetHours,
          notes: edits.notes ?? notes,
          done: edits.done ?? done,
        );
}

/// What you changed about an exam. Null means "not changed", so a new default
/// in `domain/catalogue/exams.dart` still shows up.
class ExamEdits {
  const ExamEdits({
    this.name,
    this.date,
    this.studyHours,
    this.targetHours,
    this.notes,
    this.done,
  });

  final String? name;
  final String? date;
  final num? studyHours;
  final num? targetHours;
  final String? notes;
  final bool? done;

  ExamEdits copyWith({
    String? name,
    String? date,
    num? studyHours,
    num? targetHours,
    String? notes,
    bool? done,
  }) => ExamEdits(
    name: name ?? this.name,
    date: date ?? this.date,
    studyHours: studyHours ?? this.studyHours,
    targetHours: targetHours ?? this.targetHours,
    notes: notes ?? this.notes,
    done: done ?? this.done,
  );
}
