import 'package:flutter/material.dart';

/// Every colour the screens share: smoked glass over a snowy forest, with one
/// ice blue accent. The colours of modes, projects and pillars sit next to
/// their data in `domain/`.
abstract final class AppColors {
  static const background = Color(0xFF0A121B);

  /// The glass of a card, from its top left to its bottom right corner.
  static const card = Color(0xE6223040);
  static const cardEnd = Color(0xEB121B26);
  static const cardLine = Color(0x1FBFDDF5);

  /// Lighter boxes inside a card.
  static const raised = Color(0x14CFE6FA);
  static const raisedLine = Color(0x1ACFE6FA);
  static const field = Color(0x4D060C13);
  static const track = Color(0x24CFE6FA);

  /// Menus and dialogs, which need a solid colour.
  static const menu = Color(0xFF1B2733);

  static const text = Color(0xFFF2F7FB);
  static const textSoft = Color(0xFFD3DEE8);
  static const textMuted = Color(0xFFAABAC8);
  static const textFaint = Color(0xFF94A6B6);
  static const label = Color(0xFFB4C3D0);

  static const accent = Color(0xFF8ACBFF);
  static const accentLight = Color(0xFFB9DFFF);

  /// Text and ticks on top of [accent] and the other bright colours.
  static const onAccent = Color(0xFF0B1A28);

  static const green = Color(0xFF6CC5A6);
  static const greenLight = Color(0xFF9BE0C8);
  static const greenBackground = Color(0x296CC5A6);
  static const amber = Color(0xFFDDB273);
  static const amberLight = Color(0xFFF1CF9C);
  static const amberBackground = Color(0x29DDB273);
  static const red = Color(0xFFE5838C);
  static const redLight = Color(0xFFF7AAB0);
  static const redBackground = Color(0x29E5838C);
}
