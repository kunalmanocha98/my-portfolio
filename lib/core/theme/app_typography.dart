import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The four type families of the design. Letter spacing is given in em, as in
/// the design, and converted to logical pixels here.
abstract final class AppType {
  /// Space Grotesk: headings, numbers, the marquee.
  static TextStyle display(double size,
          {FontWeight weight = FontWeight.w600,
          double em = -0.02,
          double? height,
          Color? color}) =>
      GoogleFonts.spaceGrotesk(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: em * size,
          height: height,
          color: color);

  /// Inter: body copy and controls.
  static TextStyle body(double size,
          {FontWeight weight = FontWeight.w400,
          double? height,
          Color? color}) =>
      GoogleFonts.inter(
          fontSize: size, fontWeight: weight, height: height, color: color);

  /// JetBrains Mono: eyebrows, metadata and code.
  static TextStyle mono(double size,
          {FontWeight weight = FontWeight.w400,
          double em = 0,
          double? height,
          Color? color}) =>
      GoogleFonts.jetBrainsMono(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: em * size,
          height: height,
          color: color);

  /// Caveat: the handwritten name in the header.
  static TextStyle logo(double size, {Color? color}) => GoogleFonts.caveat(
      fontSize: size, fontWeight: FontWeight.w600, height: 1, color: color);

  /// Roboto: text inside the Android device preview.
  static TextStyle roboto(double size,
          {FontWeight weight = FontWeight.w400, Color? color}) =>
      GoogleFonts.roboto(fontSize: size, fontWeight: weight, color: color);

  /// Starts downloading the loader's font (JetBrains Mono); completes when
  /// it is in, so the loader's first frame isn't drawn in a fallback font.
  static Future<void> preloadLoaderFont() =>
      GoogleFonts.pendingFonts([mono(16), mono(16, weight: FontWeight.w500)]);

  /// Starts downloading every font the page shows before any interaction;
  /// completes when they are in. Google Fonts otherwise starts each download
  /// only when text first asks for it.
  static Future<void> preload() => GoogleFonts.pendingFonts([
        for (final w in [FontWeight.w500, FontWeight.w600])
          display(16, weight: w),
        for (final w in [FontWeight.w400, FontWeight.w500, FontWeight.w600])
          body(16, weight: w),
        mono(16),
        mono(16, weight: FontWeight.w500),
        logo(16),
        for (final w in [
          FontWeight.w400,
          FontWeight.w500,
          FontWeight.w600,
          FontWeight.w700
        ])
          roboto(16, weight: w),
      ]);
}
