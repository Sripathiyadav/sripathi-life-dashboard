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
    accent: 0xFFE24B4A,
    accentBackground: 0xFF1E1212,
    accentLight: 0xFFF87171,
  ),
  free(
    label: 'Free Day',
    emoji: '🟢',
    tagline: 'Execute. No excuses.',
    note: 'Jupiter likes momentum. Batch cook, batch film, batch apply.',
    accent: 0xFF639922,
    accentBackground: 0xFF0D1A06,
    accentLight: 0xFF86C144,
  ),
  exam(
    label: 'Exam Day',
    emoji: '🟡',
    tagline: 'Study is the job.',
    note:
        'Saturn rewards steady prep. Past papers beat passive reading. '
        'Hardest subject first.',
    accent: 0xFFBA7517,
    accentBackground: 0xFF1A1200,
    accentLight: 0xFFF5A623,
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
