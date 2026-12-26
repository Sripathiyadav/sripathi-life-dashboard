import 'package:flutter/material.dart';

import '../../domain/models/tone.dart';

/// Every colour of the app: black, burgundy and white. Burgundy is for what you
/// can tap, what is going on and what needs you soon, white for what is done.
/// Only what is late or gets deleted has a brighter red.
abstract final class AppColors {
  static const background = Color(0xFF000000);

  /// The surface of a card, from its top left to its bottom right corner. The
  /// picture behind the page shines through a little.
  static const card = Color(0xBD161616);
  static const cardEnd = Color(0xBD0E0E0E);
  static const cardLine = Color(0x1FFFFFFF);

  /// Lighter boxes inside a card.
  static const raised = Color(0x14FFFFFF);
  static const raisedLine = Color(0x24FFFFFF);
  static const field = Color(0x4D000000);
  static const track = Color(0x29FFFFFF);

  /// Menus and dialogs, which need a solid colour.
  static const menu = Color(0xFF1E1E1E);

  static const text = Color(0xFFFFFFFF);
  static const textSoft = Color(0xFFF2F2F2);
  static const textMuted = Color(0xFFD1D1D1);
  static const textFaint = Color(0xFFC7C7C7);
  static const label = Color(0xFFE5E5E5);

  /// The burgundy itself, for areas with white text on them.
  static const accentFill = Color(0xFF6D001A);
  static const accentBackground = Color(0x996D001A);

  /// A brighter burgundy: bars, dots and ticks would be too dark on black.
  static const accent = Color(0xFFCC3355);

  /// Light enough to read as text.
  static const accentLight = Color(0xFFEBA7B3);

  /// Text and ticks on top of [accent] and [accentFill].
  static const onAccent = Color(0xFFFFFFFF);

  /// What is done, reached or earned.
  static const done = Color(0xFFFFFFFF);

  static const red = Color(0xFFFF453A);
  static const redLight = Color(0xFFFF7A6E);
  static const redBackground = Color(0x29FF453A);
}

/// The text colour of a [Tone]. Null is the normal text colour.
Color? toneColor(Tone tone) => switch (tone) {
  Tone.neutral => null,
  Tone.active => AppColors.text,
  Tone.good => AppColors.done,
  Tone.attention => AppColors.accentLight,
  Tone.bad => AppColors.redLight,
};
