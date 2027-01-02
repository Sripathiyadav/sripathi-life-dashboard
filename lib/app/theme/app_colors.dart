import 'package:flutter/material.dart';

import '../../domain/models/tone.dart';

/// The colours of one look, light or dark.
class AppPalette {
  const AppPalette({
    required this.background,
    required this.card,
    required this.line,
    required this.raised,
    required this.track,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.accentFill,
    required this.tint,
    required this.tickBox,
    required this.edge,
    required this.red,
  });

  final Color background;
  final Color card;
  final Color line;
  final Color raised;
  final Color track;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color accentFill;
  final Color tint;
  final Color tickBox;
  final Color edge;
  final Color red;

  static const light = AppPalette(
    background: Color(0xFFF5F5F6),
    card: Color(0xFFFFFFFF),
    line: Color(0xFFDEDEE2),
    raised: Color(0xFFF5F5F6),
    track: Color(0xFFE8E8EC),
    text: Color(0xFF17171A),
    textMuted: Color(0xFF5D5D66),
    accent: Color(0xFF7A1730),
    accentFill: Color(0xFF7A1730),
    tint: Color(0xFFF8EEF1),
    tickBox: Color(0xFF85858F),
    edge: Color(0xFFB4B4BC),
    red: Color(0xFFB3261E),
  );

  /// The background is not quite black and cards are clearly lighter, so that
  /// their shadow has something to fall on.
  static const dark = AppPalette(
    background: Color(0xFF1A1A1D),
    card: Color(0xFF29292E),
    line: Color(0xFF3E3E46),
    raised: Color(0xFF1F1F23),
    track: Color(0xFF3A3A42),
    text: Color(0xFFF2F2F4),
    textMuted: Color(0xFFA6A6AF),
    accent: Color(0xFFEBA7B3),
    accentFill: Color(0xFFB03A59),
    tint: Color(0xFF442A33),
    tickBox: Color(0xFF94949E),
    edge: Color(0xFF6C6C76),
    red: Color(0xFFFF8A80),
  );
}

/// The colours of the app right now: calm greys and one burgundy, which marks
/// what is selected, ticked off or the main thing to tap. Only what is late or
/// gets deleted is red.
///
/// They change with the look, so they can't be used in a `const` widget.
abstract final class AppColors {
  /// Set by `SriOsApp` before anything is drawn.
  static AppPalette palette = AppPalette.light;

  static Color get background => palette.background;
  static Color get card => palette.card;

  /// Around cards, and between the rows of a table.
  static Color get line => palette.line;

  /// Fields and boxes inside a card.
  static Color get raised => palette.raised;

  /// The empty part of a progress bar.
  static Color get track => palette.track;
  static Color get text => palette.text;
  static Color get textMuted => palette.textMuted;

  /// Burgundy text and icons.
  static Color get accent => palette.accent;

  /// Burgundy areas: [onAccent] goes on top of them.
  static Color get accentFill => palette.accentFill;
  static const onAccent = Color(0xFFFFFFFF);

  /// Behind what is selected.
  static Color get tint => palette.tint;

  /// The line around an empty tick box.
  static Color get tickBox => palette.tickBox;

  /// The lines of the graph.
  static Color get edge => palette.edge;
  static Color get red => palette.red;
  static Color get redBackground => palette.red.withValues(alpha: 0.1);
}

/// The text colour of a [Tone].
Color toneColor(Tone tone) => switch (tone) {
  Tone.neutral => AppColors.textMuted,
  Tone.active || Tone.good => AppColors.text,
  Tone.attention => AppColors.accent,
  Tone.bad => AppColors.red,
};
