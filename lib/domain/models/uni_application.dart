import 'tone.dart';

/// The names (not the labels) are saved, so never change them.
enum UniStatus {
  planning('Planning', Tone.neutral),
  documents('Documents', Tone.attention),
  submitted('Submitted', Tone.active),
  admitted('Admitted', Tone.good),
  rejected('Rejected', Tone.bad),

  /// The deadline passed, or the uni does not allow it.
  notApplied('Not applied', Tone.neutral);

  const UniStatus(this.label, this.tone);

  final String label;
  final Tone tone;

  bool get isDecided =>
      this == admitted || this == rejected || this == notApplied;

  /// You still have something to hand in, so the deadline counts.
  bool get isOpen => this == planning || this == documents;
}

/// Where the application is at uni-assist. The names are saved.
enum UniAssistStatus {
  notNeeded('Not needed', Tone.neutral),
  notSent('Not sent yet', Tone.attention),
  sent('Sent', Tone.active),
  inReview('In review', Tone.active),
  missingDocuments('Documents missing', Tone.bad),
  forwarded('Passed on to the uni', Tone.good);

  const UniAssistStatus(this.label, this.tone);

  final String label;
  final Tone tone;
}

/// One university you apply to.
class UniApplication {
  const UniApplication({
    required this.id,
    required this.university,
    this.program = '',
    this.deadline = '',
    this.status = UniStatus.planning,
    this.uniAssist = UniAssistStatus.notSent,
    this.requirements = '',
    this.link = '',
    this.notes = '',
  });

  final int id;
  final String university;
  final String program;

  /// `YYYY-MM-DD`, or empty. Also shown on the calendar.
  final String deadline;
  final UniStatus status;
  final UniAssistStatus uniAssist;

  /// English, grade and admission, as the uni states them.
  final String requirements;

  /// The page of the program.
  final String link;
  final String notes;

  UniApplication copyWith({
    String? university,
    String? program,
    String? deadline,
    UniStatus? status,
    UniAssistStatus? uniAssist,
    String? requirements,
    String? link,
    String? notes,
  }) => UniApplication(
    id: id,
    university: university ?? this.university,
    program: program ?? this.program,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    uniAssist: uniAssist ?? this.uniAssist,
    requirements: requirements ?? this.requirements,
    link: link ?? this.link,
    notes: notes ?? this.notes,
  );
}
