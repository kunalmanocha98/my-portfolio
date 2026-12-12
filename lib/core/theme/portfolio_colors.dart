import 'package:flutter/material.dart';

/// Accent colours a visitor can pick in the playground. Each one re-themes the
/// whole site.
enum Seed {
  lime('Lime', Color(0xFFD4F25A), Color(0xFF0C0D0E), Color(0xFF4A6400),
      onAccentLight: Color(0xFF141516)),
  sky('Sky', Color(0xFF7CC8FF), Color(0xFF06121C), Color(0xFF005A8F)),
  coral('Coral', Color(0xFFFF8A65), Color(0xFF1C0A04), Color(0xFFA3360F)),
  violet('Violet', Color(0xFFB9A6FF), Color(0xFF120A2A), Color(0xFF5A3FC0)),
  mint('Mint', Color(0xFF5EE6B0), Color(0xFF03140D), Color(0xFF006B47)),
  amber('Amber', Color(0xFFFFC24B), Color(0xFF1A1200), Color(0xFF855600));

  const Seed(this.label, this.accent, this.onAccent, this.accentTextLight,
      {Color? onAccentLight})
      : _onAccentLight = onAccentLight;

  final String label;

  /// Fill colour for accent surfaces (buttons, chips) in both modes.
  final Color accent;
  final Color onAccent;

  /// Accent used for text on the light background, where [accent] lacks
  /// contrast.
  final Color accentTextLight;
  final Color? _onAccentLight;

  Color get onAccentLight => _onAccentLight ?? onAccent;
}

/// The design tokens from the redesign, exposed through [ThemeData.extensions].
@immutable
class PortfolioColors extends ThemeExtension<PortfolioColors> {
  const PortfolioColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentText,
    required this.onAccent,
  });

  factory PortfolioColors.dark(Seed seed) => PortfolioColors(
        bg: const Color(0xFF0C0D0E),
        surface: const Color(0xFF141618),
        surface2: const Color(0xFF1C1F22),
        line: const Color(0xFF2A2E33),
        text: const Color(0xFFF2F1EC),
        muted: const Color(0xFFA4A7AC),
        accent: seed.accent,
        accentText: seed.accent,
        onAccent: seed.onAccent,
      );

  factory PortfolioColors.light(Seed seed) => PortfolioColors(
        bg: const Color(0xFFF5F4EF),
        surface: const Color(0xFFFFFFFF),
        surface2: const Color(0xFFECEBE4),
        line: const Color(0xFFDAD8CF),
        text: const Color(0xFF141516),
        muted: const Color(0xFF575B61),
        accent: seed.accent,
        accentText: seed.accentTextLight,
        onAccent: seed.onAccentLight,
      );

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentText;
  final Color onAccent;

  static PortfolioColors of(BuildContext context) =>
      Theme.of(context).extension<PortfolioColors>()!;

  @override
  PortfolioColors copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? line,
    Color? text,
    Color? muted,
    Color? accent,
    Color? accentText,
    Color? onAccent,
  }) =>
      PortfolioColors(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surface2: surface2 ?? this.surface2,
        line: line ?? this.line,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        accent: accent ?? this.accent,
        accentText: accentText ?? this.accentText,
        onAccent: onAccent ?? this.onAccent,
      );

  @override
  PortfolioColors lerp(PortfolioColors? other, double t) {
    if (other == null) return this;
    return PortfolioColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
