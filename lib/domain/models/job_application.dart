import 'tone.dart';

enum JobKind {
  werkstudent('Werkstudent'),
  fullTime('Full-time');

  const JobKind(this.label);

  final String label;
}

/// The names (not the labels) are saved, so never change them.
enum JobStatus {
  saved('To apply', Tone.neutral),
  applied('Applied', Tone.active),
  interview('Interview', Tone.attention),
  offer('Offer', Tone.good),
  rejected('Rejected', Tone.bad);

  const JobStatus(this.label, this.tone);

  final String label;
  final Tone tone;

  bool get isClosed => this == rejected;
}

/// One company you want to work for.
class JobApplication {
  const JobApplication({
    required this.id,
    required this.company,
    this.role = '',
    this.kind = JobKind.werkstudent,
    this.status = JobStatus.saved,
    this.appliedOn = '',
    this.interviewDate = '',
    this.link = '',
    this.notes = '',
    this.prepDone = const {},
  });

  final int id;
  final String company;
  final String role;
  final JobKind kind;
  final JobStatus status;

  /// `YYYY-MM-DD`, or empty while it is not sent.
  final String appliedOn;

  /// `YYYY-MM-DD`, or empty. Also shown on the calendar.
  final String interviewDate;
  final String link;
  final String notes;

  /// Ids of the finished steps of the interview prep.
  final Set<String> prepDone;

  JobApplication copyWith({
    String? company,
    String? role,
    JobKind? kind,
    JobStatus? status,
    String? appliedOn,
    String? interviewDate,
    String? link,
    String? notes,
    Set<String>? prepDone,
  }) => JobApplication(
    id: id,
    company: company ?? this.company,
    role: role ?? this.role,
    kind: kind ?? this.kind,
    status: status ?? this.status,
    appliedOn: appliedOn ?? this.appliedOn,
    interviewDate: interviewDate ?? this.interviewDate,
    link: link ?? this.link,
    notes: notes ?? this.notes,
    prepDone: prepDone ?? this.prepDone,
  );
}

/// One step of the interview prep.
class PrepStep {
  const PrepStep(this.id, this.text);

  /// Saved with your progress, so never change it.
  final String id;
  final String text;
}
