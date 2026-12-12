import 'package:flutter/material.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/hoverable.dart';

enum PillVariant { filled, ghost, inverse }

/// Rounded call-to-action button that lifts 2px on hover.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PillVariant.filled,
    this.height = 52,
    this.expand = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final PillVariant variant;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final (bg, fg) = switch (variant) {
      PillVariant.filled => (c.accent, c.onAccent),
      PillVariant.ghost => (Colors.transparent, c.text),
      PillVariant.inverse => (c.text, c.bg),
    };
    return Hoverable(
      builder: (context, hovered) => AnimatedContainer(
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, hovered ? -2 : 0, 0),
        child: TextButton(
          onPressed: onPressed,
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(
                Size(expand ? double.infinity : 0, height)),
            padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 24)),
            backgroundColor: WidgetStatePropertyAll(bg),
            foregroundColor: WidgetStatePropertyAll(fg),
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            shape: const WidgetStatePropertyAll(StadiumBorder()),
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return BorderSide(color: c.accentText, width: 2);
              }
              if (variant != PillVariant.ghost) return BorderSide.none;
              return BorderSide(color: hovered ? c.text : c.line);
            }),
            textStyle: WidgetStatePropertyAll(
                AppType.body(16, weight: FontWeight.w600)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(label, textAlign: TextAlign.center)),
              if (icon != null) ...[
                const SizedBox(width: 10),
                Icon(icon, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A toggle chip. Selected pills invert to text-on-background, as in the
/// design's filter and tab pills.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.mono = false,
    this.bordered = true,
    this.height = 44,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final bool mono;
  final bool bordered;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final fg = selected ? c.bg : c.text;
    final style = mono
        ? AppType.mono(13, color: fg)
        : AppType.body(14, weight: FontWeight.w600, color: fg);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: height,
            padding: EdgeInsets.symmetric(horizontal: mono ? 14 : 16),
            decoration: ShapeDecoration(
              color: selected ? c.text : Colors.transparent,
              shape: StadiumBorder(
                  side: bordered ? BorderSide(color: c.line) : BorderSide.none),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: style),
                if (count != null) ...[
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: 0.7,
                    child: Text('$count', style: AppType.mono(12, color: fg)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline text link that turns accent on hover. External links get the
/// north-east arrow.
class TextLink extends StatelessWidget {
  const TextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.north_east,
    this.style,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Semantics(
      link: true,
      child: Hoverable(
        cursor: SystemMouseCursors.click,
        builder: (context, hovered) {
          final color = hovered ? c.accentText : (style?.color ?? c.text);
          return GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(label,
                        style:
                            (style ?? AppType.body(14, weight: FontWeight.w600))
                                .copyWith(color: color)),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 6),
                    Icon(icon, size: 14, color: color),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Round 44px icon button with a hairline border, used in the header.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(
        fixedSize: const Size(44, 44),
        backgroundColor: c.surface,
        foregroundColor: c.text,
        side: BorderSide(color: c.line),
      ),
    );
  }
}

/// A row of [ChoicePill]s in one rounded track, for picking one of a few
/// options (platform, playground tab).
class PillGroup<T> extends StatelessWidget {
  const PillGroup({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.height = 44,
  });

  /// What the group chooses, for screen readers.
  final String label;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Semantics(
      label: label,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: ShapeDecoration(
          color: c.surface,
          shape: StadiumBorder(side: BorderSide(color: c.line)),
        ),
        // Wraps rather than overflows on a narrow screen or at large text.
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final (value, text) in options)
              ChoicePill(
                label: text,
                selected: value == selected,
                bordered: false,
                height: height,
                onTap: () => onSelected(value),
              ),
          ],
        ),
      ),
    );
  }
}
