import 'package:flutter/material.dart';

/// Every colour the screens share: smoked glass over a snowy forest, with one
/// ice blue accent. The colours of modes, projects and pillars sit next to
/// their data in `domain/`.
abstract final class AppColors {
  static const background = Color(0xFF0A121B);

  /// The glass of a card, from its top left to its bottom right corner.
  static const card = Color(0xF01E2B39);
  static const cardEnd = Color(0xF5101923);
  static const cardLine = Color(0x33BFDDF5);

  /// Lighter boxes inside a card.
  static const raised = Color(0x14CFE6FA);
  static const raisedLine = Color(0x2ECFE6FA);
  static const field = Color(0x4D060C13);
  static const track = Color(0x24CFE6FA);

  /// Menus and dialogs, which need a solid colour.
  static const menu = Color(0xFF1B2733);

  static const text = Color(0xFFFFFFFF);
  static const textSoft = Color(0xFFE8EFF5);
  static const textMuted = Color(0xFFD0DBE5);
  static const textFaint = Color(0xFFBCCAD6);
  static const label = Color(0xFFD6E1EB);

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
  static const redLight = Color(0xFFFFB9BE);
  static const redBackground = Color(0x29E5838C);
}
