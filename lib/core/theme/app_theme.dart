import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';

abstract final class AppTheme {
  static ThemeData build(Brightness brightness, Seed seed) {
    final colors = brightness == Brightness.dark
        ? PortfolioColors.dark(seed)
        : PortfolioColors.light(seed);
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final scheme =
        ColorScheme.fromSeed(seedColor: seed.accent, brightness: brightness)
            .copyWith(
      primary: colors.accentText,
      onPrimary: colors.onAccent,
      surface: colors.surface,
      onSurface: colors.text,
      outline: colors.line,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      // Flat like the design: no ripple or hover wash, but keyboard focus
      // shows.
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: colors.accentText.withValues(alpha: 0.24),
      canvasColor: colors.bg,
      dividerColor: colors.line,
      textTheme: GoogleFonts.interTextTheme(base.textTheme)
          .apply(bodyColor: colors.text, displayColor: colors.text),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accentText,
        selectionColor: colors.accent.withValues(alpha: 0.35),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accentText,
        thumbColor: colors.accentText,
        inactiveTrackColor: colors.line,
        overlayColor: colors.accentText.withValues(alpha: 0.12),
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.text,
        contentTextStyle: TextStyle(color: colors.bg),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [colors],
    );
  }
}
