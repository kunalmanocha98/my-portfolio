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
}
