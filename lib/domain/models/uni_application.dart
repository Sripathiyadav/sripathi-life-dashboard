/// The names (not the labels) are saved, so never change them.
enum UniStatus {
  planning('📝 Planning', 0xFFB9C7D4),
  documents('📂 Documents', 0xFFDDB273),
  submitted('📤 Submitted', 0xFF8ACBFF),
  admitted('🎉 Admitted', 0xFF6CC5A6),
  rejected('🚪 Rejected', 0xFFE5838C);

  const UniStatus(this.label, this.color);

  final String label;
  final int color;

  bool get isDecided => this == admitted || this == rejected;
}

/// Where the application is at uni-assist. The names are saved.
enum UniAssistStatus {
  notNeeded('Not needed', 0xFFB9C7D4),
  notSent('Not sent yet', 0xFFDDB273),
  sent('Sent', 0xFF8ACBFF),
  inReview('In review', 0xFF8ACBFF),
  missingDocuments('Documents missing', 0xFFE5838C),
  forwarded('Passed on to the uni', 0xFF6CC5A6);

  const UniAssistStatus(this.label, this.color);

  final String label;
  final int color;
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
    this.notes = '',
  });

  final int id;
  final String university;
  final String program;

  /// `YYYY-MM-DD`, or empty. Also shown on the Week page.
  final String deadline;
  final UniStatus status;
  final UniAssistStatus uniAssist;
  final String notes;

  UniApplication copyWith({
    String? university,
    String? program,
    String? deadline,
    UniStatus? status,
    UniAssistStatus? uniAssist,
    String? notes,
  }) => UniApplication(
    id: id,
    university: university ?? this.university,
    program: program ?? this.program,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    uniAssist: uniAssist ?? this.uniAssist,
    notes: notes ?? this.notes,
  );
}
