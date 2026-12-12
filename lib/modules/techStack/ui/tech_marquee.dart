import 'package:flutter/material.dart';
import 'package:portfolio/core/inspect/inspect_frame.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/modules/techStack/bloc/tech_bloc.dart';
import 'package:portfolio/modules/techStack/model/tech_stack_model.dart';

/// Endless strip of technologies under the hero. Runs only while on screen
/// and not hovered, and stands still when the OS asks for reduced motion.
class TechMarquee extends StatelessWidget {
  const TechMarquee({super.key});

  @override
  Widget build(BuildContext context) =>
      ContentBuilder<TechBloc, TechStackResponse>(
        builder: (context, tech) => tech.marquee.isEmpty
            ? const SizedBox.shrink()
            : _Strip(items: tech.marquee),
      );
}

class _Strip extends StatefulWidget {
  const _Strip({required this.items});

  final List<String> items;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> with SingleTickerProviderStateMixin {
  static const _gap = 40.0;
  static const _diamond = 8.0;

  late final AnimationController _scroll =
      AnimationController(vsync: this, duration: const Duration(seconds: 38));
  ScrollPosition? _page;
  var _reduceMotion = false;
  var _screenHeight = 0.0;
  var _hovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = context.reduceMotion;
    _screenHeight = MediaQuery.sizeOf(context).height;
    _page?.removeListener(_sync);
    _page = Scrollable.maybeOf(context)?.position?..addListener(_sync);
    // Layout hasn't run yet on the first call.
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  /// Every animation frame repaints the page, so the strip only runs while
  /// someone can see it.
  void _sync() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final top =
        box != null && box.hasSize ? box.localToGlobal(Offset.zero).dy : 0;
    final onScreen = top < _screenHeight && top + (box?.size.height ?? 0) > 0;
    final run = onScreen && !_hovered && !_reduceMotion;
    if (run && !_scroll.isAnimating) {
      _scroll.repeat();
    } else if (!run && _scroll.isAnimating) {
      _scroll.stop();
    }
  }

  @override
  void dispose() {
    _page?.removeListener(_sync);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final style = AppType.display(context.fluid(22, 2.6, 32),
        weight: FontWeight.w500, em: -0.02, color: c.text);

    // Width of one copy of the strip, so it can loop seamlessly.
    final painter = TextPainter(textDirection: TextDirection.ltr);
    var copyWidth = 0.0;
    for (final item in widget.items) {
      painter.text = TextSpan(text: item, style: style);
      painter.layout();
      copyWidth += painter.width + _gap + _diamond + _gap;
    }
    final lineHeight = painter.height;
    painter.dispose();
    final copies = (context.viewportWidth / copyWidth).ceil() + 1;

    Widget copy({required bool visibleToReaders}) {
      final row = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in widget.items) ...[
            Text(item, style: style),
            const SizedBox(width: _gap),
            Transform.rotate(
              angle: 0.785398,
              child:
                  Container(width: _diamond, height: _diamond, color: c.accent),
            ),
            const SizedBox(width: _gap),
          ],
        ],
      );
      return visibleToReaders ? row : ExcludeSemantics(child: row);
    }

    return InspectFrame(
      label: 'RepaintBoundary → Transform.translate',
      child: Container(
        height: lineHeight + 36,
        decoration: BoxDecoration(
          border: Border.symmetric(horizontal: BorderSide(color: c.line)),
        ),
        child: MouseRegion(
          onEnter: (_) {
            _hovered = true;
            _sync();
          },
          onExit: (_) {
            _hovered = false;
            _sync();
          },
          child: ClipRect(
            child: OverflowBox(
              maxWidth: double.infinity,
              alignment: Alignment.centerLeft,
              // Its own layer, so each tick repaints only the strip.
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(-_scroll.value * copyWidth, 0),
                    child: child,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < copies; i++)
                        copy(visibleToReaders: i == 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
