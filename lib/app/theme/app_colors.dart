import 'package:flutter/material.dart';

import '../../domain/models/tone.dart';

/// Every colour of the app, after Apple's dark design: neutral greys, one blue
/// for what you can tap or what is going on, and green, amber and red only
/// where they say something (reached, soon, late).
abstract final class AppColors {
  static const background = Color(0xFF0B0B0C);

  /// The surface of a card, from its top left to its bottom right corner.
  static const card = Color(0xF5202022);
  static const cardEnd = Color(0xF519191B);
  static const cardLine = Color(0x1FFFFFFF);

  /// Lighter boxes inside a card.
  static const raised = Color(0x14FFFFFF);
  static const raisedLine = Color(0x24FFFFFF);
  static const field = Color(0x4D000000);
  static const track = Color(0x29FFFFFF);

  /// Menus and dialogs, which need a solid colour.
  static const menu = Color(0xFF2C2C2E);

  static const text = Color(0xFFFFFFFF);
  static const textSoft = Color(0xFFF2F2F7);
  static const textMuted = Color(0xFFD1D1D6);
  static const textFaint = Color(0xFFC7C7CC);
  static const label = Color(0xFFE5E5EA);

  /// The one accent: for bars, dots and ticks.
  static const accent = Color(0xFF0A84FF);

  /// The same blue, light enough to read as text.
  static const accentLight = Color(0xFF6CB4FF);

  /// The same blue, dark enough for white text on it.
  static const accentFill = Color(0xFF0071E3);
  static const accentBackground = Color(0x290A84FF);

  /// Text and ticks on top of [accent] and [accentFill].
  static const onAccent = Color(0xFFFFFFFF);

  static const green = Color(0xFF30D158);
  static const greenLight = Color(0xFF5BDD7C);
  static const amber = Color(0xFFFF9F0A);
  static const amberLight = Color(0xFFFFB340);
  static const red = Color(0xFFFF453A);
  static const redLight = Color(0xFFFF8A82);
  static const redBackground = Color(0x29FF453A);
}

/// The text colour of a [Tone]. Null is the normal text colour.
Color? toneColor(Tone tone) => switch (tone) {
  Tone.neutral => null,
  Tone.active => AppColors.accentLight,
  Tone.good => AppColors.greenLight,
  Tone.attention => AppColors.amberLight,
  Tone.bad => AppColors.redLight,
};
