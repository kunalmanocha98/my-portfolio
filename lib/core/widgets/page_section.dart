import 'package:flutter/material.dart';
import 'package:portfolio/core/inspect/inspect_frame.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';

/// Centres a page section at the content width with the page gutter, and
/// tags it in Inspect mode.
class PageSection extends StatelessWidget {
  const PageSection({
    super.key,
    required this.inspectLabel,
    required this.child,
    this.top,
    this.bottom,
  });

  final String inspectLabel;
  final Widget child;

  /// Vertical padding; defaults to the design's clamp(56, 7vw, 96).
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final v = context.fluid(56, 7, 96);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
        child: InspectFrame(
          label: inspectLabel,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                context.gutter, top ?? v, context.gutter, bottom ?? v),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Mono eyebrow ("01 · Capabilities") over a large heading, with an optional
/// widget on the right that wraps under it on narrow screens.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.description,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? description;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow(eyebrow),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(title,
              style: AppType.display(context.fluid(36, 4.6, 56),
                  em: -0.03, height: 1.02)),
        ),
        if (description != null) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(description!,
                style: AppType.body(16, height: 1.6, color: c.muted)),
          ),
        ],
      ],
    );
    if (trailing == null) return heading;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 32,
      runSpacing: 24,
      children: [heading, trailing!],
    );
  }
}

/// Uppercase mono label in the accent colour.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.size = 13, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: AppType.mono(size,
            weight: FontWeight.w500,
            em: 0.06,
            color: color ?? PortfolioColors.of(context).accentText),
      );
}
