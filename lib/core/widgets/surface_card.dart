import 'package:flutter/material.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/hoverable.dart';

/// Bordered surface. With [lift] it rises 4px and takes an accent border on
/// hover.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.radius = 24,
    this.lift = false,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool lift;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    Widget card(bool hovered) => AnimatedContainer(
          duration: context.reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 250),
          transform: Matrix4.translationValues(0, hovered ? -4 : 0, 0),
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? c.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: hovered ? c.accentText : c.line),
          ),
          child: child,
        );
    if (!lift) return card(false);
    return Hoverable(builder: (context, hovered) => card(hovered));
  }
}

/// Small rounded mono label on the secondary surface.
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
          color: c.surface2, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: AppType.mono(12, color: c.text)),
    );
  }
}

/// A big number with a muted caption under it.
class MetricStat extends StatelessWidget {
  const MetricStat({
    super.key,
    required this.value,
    required this.label,
    this.valueSize = 32,
    this.labelSize = 13,
    this.gap = 2,
  });

  final String value;
  final String label;
  final double valueSize;
  final double labelSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: AppType.display(valueSize, height: 1.1)),
        SizedBox(height: gap),
        Text(label, style: AppType.body(labelSize, color: c.muted)),
      ],
    );
  }
}
