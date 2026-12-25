/// The three kinds of day. The mode decides which habits show up on Today.
///
/// Colours are plain ARGB numbers, so this layer does not depend on Flutter.
enum DayMode {
  work(
    label: 'Work Day',
    emoji: '🔴',
    tagline: 'Survive + 1 micro-win',
    note:
        'Every work day you still hit the non-negotiables is a point for '
        'Saturn. Commute = German time.',
    accent: 0xFFE5838C,
    accentBackground: 0x29E5838C,
    accentLight: 0xFFF7AAB0,
  ),
  free(
    label: 'Free Day',
    emoji: '🟢',
    tagline: 'Execute. No excuses.',
    note: 'Jupiter likes momentum. Batch cook, batch film, batch apply.',
    accent: 0xFF6CC5A6,
    accentBackground: 0x296CC5A6,
    accentLight: 0xFF9BE0C8,
  ),
  exam(
    label: 'Exam Day',
    emoji: '🟡',
    tagline: 'Study is the job.',
    note:
        'Saturn rewards steady prep. Past papers beat passive reading. '
        'Hardest subject first.',
    accent: 0xFFDDB273,
    accentBackground: 0x29DDB273,
    accentLight: 0xFFF1CF9C,
  );

  const DayMode({
    required this.label,
    required this.emoji,
    required this.tagline,
    required this.note,
    required this.accent,
    required this.accentBackground,
    required this.accentLight,
  });

  final String label;
  final String emoji;
  final String tagline;
  final String note;
  final int accent;
  final int accentBackground;
  final int accentLight;
}
