/// The three kinds of day. The mode decides which habits show up on Today.
enum DayMode {
  work(
    label: 'Work Day',
    note:
        'Every work day you still hit the non-negotiables is a point for '
        'Saturn. Commute = German time.',
  ),
  free(
    label: 'Free Day',
    note: 'Jupiter likes momentum. Batch cook, batch film, batch apply.',
  ),
  exam(
    label: 'Exam Day',
    note:
        'Saturn rewards steady prep. Past papers beat passive reading. '
        'Hardest subject first.',
  );

  const DayMode({required this.label, required this.note});

  final String label;
  final String note;
}
