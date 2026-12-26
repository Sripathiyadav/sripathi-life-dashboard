import 'package:flutter/material.dart';

import 'app_colors.dart';

export 'app_colors.dart';

/// Text sizes. Change the colour with `.copyWith(color: ...)`.
abstract final class AppText {
  static const small = TextStyle(fontSize: 13, color: AppColors.textFaint);
  static const body = TextStyle(fontSize: 15, color: AppColors.text);
  static const strong = TextStyle(
    fontSize: 15,
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    fontSize: 24,
    color: Colors.white,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.3,
  );
  static const number = TextStyle(
    fontSize: 26,
    color: AppColors.text,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.5,
  );
  static const label = TextStyle(
    fontSize: 14,
    color: AppColors.label,
    fontWeight: FontWeight.w600,
  );
}

/// How round the corners are.
abstract final class AppRadius {
  static const card = 26.0;
  static const box = 14.0;
}

abstract final class AppTheme {
  /// The free sans serif closest to Apple's San Francisco, whose licence does
  /// not allow shipping it with a web app.
  static const font = 'Inter';

  /// Draws the emoji, which Inter does not have. See tool/emoji_font.sh.
  static const fallbackFonts = ['AppEmoji'];

  /// The app is always dark.
  static ThemeData get dark {
    const shape = StadiumBorder();
    const buttonText = TextStyle(
      fontFamily: font,
      fontFamilyFallback: fallbackFonts,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.box),
      borderSide: BorderSide(color: color),
    );

    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: font,
      fontFamilyFallback: fallbackFonts,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.dark,
        primary: AppColors.accentFill,
        onPrimary: AppColors.onAccent,
        secondaryContainer: AppColors.menu,
        onSecondaryContainer: AppColors.text,
        surface: AppColors.menu,
        error: AppColors.red,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          textStyle: buttonText,
          padding: buttonPadding,
          minimumSize: const Size(40, 40),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSoft,
          backgroundColor: AppColors.raised,
          side: const BorderSide(color: AppColors.raisedLine),
          shape: shape,
          textStyle: buttonText,
          padding: buttonPadding,
          minimumSize: const Size(40, 40),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.textSoft),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accentLight,
          textStyle: buttonText,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(40, 36),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        hintStyle: AppText.small,
        enabledBorder: border(AppColors.track),
        focusedBorder: border(AppColors.accent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.menu,
        contentTextStyle: AppText.small.copyWith(color: AppColors.text),
        shape: shape,
      ),
      sliderTheme: const SliderThemeData(
        trackHeight: 4,
        activeTrackColor: AppColors.accent,
        thumbColor: Colors.white,
      ),
    );
  }
}
