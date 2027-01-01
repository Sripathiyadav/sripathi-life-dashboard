import 'package:flutter/material.dart';

import 'app_colors.dart';

export 'app_colors.dart';

/// Text sizes: each is about 1.618 times the second next smaller one. Change
/// the colour with `.copyWith(color: ...)`.
abstract final class AppText {
  static TextStyle get small => TextStyle(
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0,
    color: AppColors.textMuted,
  );
  static TextStyle get body => TextStyle(
    fontSize: 16,
    height: 21 / 16,
    letterSpacing: 0,
    color: AppColors.text,
  );

  /// Headings of cards.
  static TextStyle get strong => body.copyWith(fontWeight: FontWeight.w600);

  /// The name of the app, the date, and the title of a sheet.
  static TextStyle get title => TextStyle(
    fontSize: 21,
    height: 26 / 21,
    color: AppColors.text,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.21,
  );

  /// The name of a page, and big numbers.
  static TextStyle get number => TextStyle(
    fontSize: 34,
    height: 42 / 34,
    color: AppColors.text,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.68,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// The steps between things. Two neighbours add up to the next one.
abstract final class AppSpace {
  static const xs = 5.0;
  static const s = 8.0;
  static const m = 13.0;
  static const l = 21.0;
  static const xl = 34.0;
  static const xxl = 55.0;
}

/// The shadows, from flat to high. Each is a thin one that draws the edge and a
/// soft one that lifts. In the dark they are stronger, or nobody would see them.
/// The Figma file "Sri OS design board" has the same ones.
abstract final class AppShadow {
  /// Under cards and the menu. It ends where the next card starts.
  static List<BoxShadow> get card =>
      _shadow(near: 0.05, far: 0.07, y: AppSpace.s, blur: AppSpace.l);

  /// Under the round plus.
  static List<BoxShadow> get plus =>
      _shadow(near: 0.13, far: 0.21, y: AppSpace.xs, blur: AppSpace.m);

  /// Under what opens on top of a page.
  static List<BoxShadow> get sheet =>
      _shadow(near: 0.08, far: 0.21, y: AppSpace.l, blur: AppSpace.xxl);

  static List<BoxShadow> _shadow({
    required double near,
    required double far,
    required double y,
    required double blur,
  }) {
    final strength = AppColors.palette == AppPalette.dark ? 3.0 : 1.0;
    Color black(double alpha) =>
        Colors.black.withValues(alpha: (alpha * strength).clamp(0, 0.55));
    return [
      BoxShadow(color: black(near), offset: const Offset(0, 1), blurRadius: 3),
      BoxShadow(color: black(far), offset: Offset(0, y), blurRadius: blur),
    ];
  }
}

/// How round the corners are.
abstract final class AppRadius {
  static const card = 26.0;
  static const box = 13.0;
  static const tick = 6.0;
}

abstract final class AppTheme {
  /// The free sans serif closest to Apple's San Francisco, whose licence does
  /// not allow shipping it with a web app.
  static const font = 'Inter';

  /// Draws the emoji, which Inter does not have. See tool/emoji_font.sh.
  static const fallbackFonts = ['AppEmoji'];

  /// How high buttons are. A finger needs more room than a mouse.
  static double controlHeight(bool isWide) => isWide ? 34 : 44;

  /// The look of buttons, fields, menus... in the colours of
  /// [AppColors.palette].
  static ThemeData of(Brightness brightness, {required bool isWide}) {
    const shape = StadiumBorder();
    const buttonText = TextStyle(
      fontFamily: font,
      fontFamilyFallback: fallbackFonts,
      fontSize: 16,
      fontWeight: FontWeight.w400,
    );
    final size = Size.square(controlHeight(isWide));
    final padding = EdgeInsets.symmetric(horizontal: isWide ? 17 : 21);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.box),
      borderSide: BorderSide(color: color),
    );

    return ThemeData(
      brightness: brightness,
      fontFamily: font,
      fontFamilyFallback: fallbackFonts,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.line,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.light.accentFill,
        brightness: brightness,
        primary: AppColors.accentFill,
        onPrimary: AppColors.onAccent,
        surface: AppColors.card,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.textMuted,
        surfaceContainerHigh: AppColors.card,
        surfaceContainerHighest: AppColors.raised,
        outline: AppColors.tickBox,
        error: AppColors.red,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        contentTextStyle: AppText.body.copyWith(
          fontFamily: font,
          fontFamilyFallback: fallbackFonts,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accentFill,
          foregroundColor: AppColors.onAccent,
          shape: shape,
          textStyle: buttonText.copyWith(fontWeight: FontWeight.w600),
          padding: padding,
          minimumSize: size,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          backgroundColor: AppColors.card,
          side: BorderSide(color: AppColors.line),
          shape: shape,
          textStyle: buttonText,
          padding: padding,
          minimumSize: size,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.textMuted),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: buttonText,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          minimumSize: size,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: AppColors.raised,
        contentPadding: const EdgeInsets.all(AppSpace.m),
        hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
        enabledBorder: border(AppColors.line),
        focusedBorder: border(AppColors.accent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        contentTextStyle: AppText.body.copyWith(
          fontFamily: font,
          fontFamilyFallback: fallbackFonts,
          color: AppColors.card,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.box),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.onAccent),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.accentFill
              : AppColors.tickBox,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 5,
        activeTrackColor: AppColors.accentFill,
        inactiveTrackColor: AppColors.track,
        thumbColor: AppColors.accentFill,
      ),
    );
  }
}
