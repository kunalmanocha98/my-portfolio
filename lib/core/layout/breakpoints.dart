import 'package:flutter/widgets.dart';

/// Widths at which the layout changes, taken from the design.
abstract final class Breakpoints {
  /// Below this the nav links collapse into a menu button.
  static const double navCollapse = 760;

  /// Below this the Inspect button shows its icon only.
  static const double inspectLabel = 900;

  /// Below this the featured capability card stops spanning two columns.
  static const double featureSpan = 740;

  /// Content never grows wider than this.
  static const double maxContent = 1200;
}

extension FluidSize on BuildContext {
  double get viewportWidth => MediaQuery.sizeOf(this).width;

  /// CSS `clamp(min, vw% of the viewport, max)`, which the design uses for
  /// type and spacing.
  double fluid(double min, double vw, double max) =>
      (viewportWidth * vw / 100).clamp(min, max);

  /// Horizontal page gutter: clamp(20, 5vw, 48).
  double get gutter => fluid(20, 5, 48);

  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}
