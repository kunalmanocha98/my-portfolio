import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/modules/home/bloc/home_bloc.dart';
import 'package:portfolio/modules/home/state/home_state.dart';

/// Start-up screen: the page's widget tree, drawn node by node, with each
/// section ticked off when its content has actually loaded.
class WidgetTreeLoader extends StatefulWidget {
  const WidgetTreeLoader({super.key});

  @override
  State<WidgetTreeLoader> createState() => _WidgetTreeLoaderState();
}

class _WidgetTreeLoaderState extends State<WidgetTreeLoader>
    with SingleTickerProviderStateMixin {
  static const _stagger = Duration(milliseconds: 70);
  late final AnimationController _build;

  @override
  void initState() {
    super.initState();
    _build = AnimationController(vsync: this, duration: _stagger * 14)
      ..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) _build.value = 1;
  }

  @override
  void dispose() {
    _build.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final state = context.watch<HomeBloc>().state;
    final lines = _lines(state);
    final total = state.steps.length;

    return ColoredBox(
      color: c.bg,
      child: Center(
        child: Semantics(
          liveRegion: true,
          label: 'Loading, ${state.doneCount} of $total sections ready',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('kunalmanocha.com',
                              style: AppType.mono(12, color: c.muted)),
                        ),
                        Text('${state.doneCount}/$total',
                            style: AppType.mono(12, color: c.muted)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    for (final (i, line) in lines.indexed)
                      _Appear(
                        animation: CurvedAnimation(
                          parent: _build,
                          curve: Interval((i / lines.length) * 0.85,
                              (i / lines.length) * 0.85 + 0.15,
                              curve: Curves.easeOut),
                        ),
                        child: _TreeLine(line: line),
                      ),
                    const SizedBox(height: 20),
                    _Progress(value: total == 0 ? 0 : state.doneCount / total),
                    if (state.anyFailed) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(AppStrings.loadFailed,
                                style: AppType.body(13, color: c.muted)),
                          ),
                          TextLink(
                            label: 'Continue anyway',
                            icon: null,
                            onTap: context.read<HomeBloc>().skip,
                            style: AppType.mono(12, weight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<_Line> _lines(HomeState state) {
    final sections = [
      ('SliverAppBar', LoadStep.done),
      for (final MapEntry(key: name, value: step) in state.steps.entries) ...[
        (name, step),
        // The playground has no remote content, so it is ready at once.
        if (name == 'Projects') ('Playground', LoadStep.done),
      ],
    ];
    return [
      _Line('', 'MaterialApp',
          state.fontsReady ? LoadStep.done : LoadStep.pending),
      const _Line('└─ ', 'MultiBlocProvider', null),
      const _Line('   └─ ', 'Scaffold', null),
      for (final (i, (name, step)) in sections.indexed)
        _Line(i == sections.length - 1 ? '      └─ ' : '      ├─ ', name, step),
    ];
  }
}

class _Line {
  const _Line(this.branch, this.name, this.step);

  final String branch;
  final String name;

  /// Null for structural nodes that have nothing to load.
  final LoadStep? step;
}

class _TreeLine extends StatelessWidget {
  const _TreeLine({required this.line});

  final _Line line;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final style = AppType.mono(13, height: 1.9);
    final step = line.step;
    return Row(
      children: [
        Text(line.branch, style: style.copyWith(color: c.line)),
        Text(line.name,
            style: style.copyWith(
                color: step == LoadStep.pending ? c.muted : c.text)),
        if (step != null) ...[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('.' * 80,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: style.copyWith(color: c.line)),
            ),
          ),
          switch (step) {
            // An icon rather than a ✓ glyph: a glyph the loaded fonts lack
            // makes the browser download a fallback font for it.
            LoadStep.done => Icon(Icons.check_rounded,
                size: style.fontSize, color: c.accentText),
            LoadStep.pending => _Pending(style: style.copyWith(color: c.muted)),
            LoadStep.failed => TextLink(
                label: AppStrings.retry,
                icon: null,
                style: style.copyWith(fontWeight: FontWeight.w500),
                onTap: () => context.read<HomeBloc>().retry(line.name),
              ),
          },
        ],
      ],
    );
  }
}

/// Three dots that pulse while a section loads.
class _Pending extends StatefulWidget {
  const _Pending({required this.style});

  final TextStyle style;

  @override
  State<_Pending> createState() => _PendingState();
}

class _PendingState extends State<_Pending>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return Text('···', style: widget.style);
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Opacity(
              opacity: ((_pulse.value * 3 - i) % 3) < 1 ? 1 : 0.3,
              child: Text('·', style: widget.style),
            ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(1),
      child: SizedBox(
        height: 2,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.line)),
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              widthFactor: value,
              heightFactor: 1,
              child: ColoredBox(color: c.accentText),
            ),
          ],
        ),
      ),
    );
  }
}

class _Appear extends StatelessWidget {
  const _Appear({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(-0.02, 0), end: Offset.zero)
              .animate(animation),
          child: child,
        ),
      );
}
