import 'package:flutter/material.dart';

/// Every colour the screens share. The colours of modes, projects and pillars
/// sit next to their data in `domain/`.
abstract final class AppColors {
  static const background = Color(0xFF0A0A0A);
  static const card = Color(0xFF111111);
  static const cardLine = Color(0xFF222222);
  static const raised = Color(0xFF1A1A1A);
  static const raisedLine = Color(0xFF2A2A2A);
  static const field = Color(0xFF111827);
  static const track = Color(0xFF1F2937);

  static const text = Color(0xFFF0F0F0);
  static const textSoft = Color(0xFFD1D5DB);
  static const textMuted = Color(0xFF9CA3AF);
  static const textFaint = Color(0xFF7C8493);
  static const label = Color(0xFF858585);

  static const purple = Color(0xFF7F77DD);
  static const purpleLight = Color(0xFFA9A3EE);
  static const green = Color(0xFF639922);
  static const greenLight = Color(0xFF86C144);
  static const greenBackground = Color(0xFF0D1A06);
  static const amber = Color(0xFFBA7517);
  static const amberLight = Color(0xFFF5A623);
  static const amberBackground = Color(0xFF1A1200);
  static const red = Color(0xFFE24B4A);
  static const redLight = Color(0xFFF87171);
  static const redBackground = Color(0xFF1E1212);
}
