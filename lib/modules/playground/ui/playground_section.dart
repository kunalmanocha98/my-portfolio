import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/inspect/inspect_frame.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/core/widgets/surface_card.dart';
import 'package:portfolio/modules/playground/bloc/playground_cubit.dart';
import 'package:portfolio/modules/playground/ui/playground_code.dart';
import 'package:portfolio/modules/theme/bloc/theme_bloc.dart';
import 'package:portfolio/modules/theme/event/theme_event.dart';

/// Real Flutter APIs to play with, next to the Dart that produces them.
class PlaygroundSection extends StatelessWidget {
  const PlaygroundSection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlaygroundCubit>().state;
    final cubit = context.read<PlaygroundCubit>();
    final controls = switch (state.tab) {
      PlaygroundTab.animation => _AnimationControls(state: state),
      PlaygroundTab.layout => _LayoutControls(state: state),
      PlaygroundTab.theme => const _ThemeControls(),
    };

    return PageSection(
      inspectLabel: 'switch (tab) → AnimatedAlign | Flex | ThemeData',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            eyebrow: AppStrings.playgroundEyebrow,
            title: AppStrings.playgroundTitle,
            description: AppStrings.playgroundIntro,
            trailing: PillGroup(
              label: 'Playground',
              options: const [
                (PlaygroundTab.animation, 'Animation'),
                (PlaygroundTab.layout, 'Layout'),
                (PlaygroundTab.theme, 'Theme'),
              ],
              selected: state.tab,
              onSelected: cubit.showTab,
            ),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(builder: (context, box) {
            final card = SurfaceCard(
              radius: 28,
              padding: EdgeInsets.all(context.fluid(20, 3, 32)),
              child: controls,
            );
            final code = _CodePanel(state: state);
            if (box.maxWidth < 440 + 20 + 400) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [card, const SizedBox(height: 20), code],
              );
            }
            // A table row, not IntrinsicHeight: the controls set the height
            // and the code panel fills it, and the controls' LayoutBuilders
            // can't report intrinsic sizes.
            return Table(
              columnWidths: const {
                0: FlexColumnWidth(440),
                1: FixedColumnWidth(20),
                2: FlexColumnWidth(400),
              },
              children: [
                TableRow(children: [
                  card,
                  const SizedBox.shrink(),
                  TableCell(
                    verticalAlignment: TableCellVerticalAlignment.fill,
                    child: code,
                  ),
                ]),
              ],
            );
          }),
        ],
      ),
    );
  }
}

/// Mono caption above a control, as in the design.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label,
              style:
                  AppType.mono(12, color: PortfolioColors.of(context).muted)),
          const SizedBox(height: 10),
          child,
        ],
      );
}

class _Chips<T extends Enum> extends StatelessWidget {
  const _Chips(
      {required this.values, required this.selected, required this.onTap});

  final List<T> values;
  final T selected;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in values)
            ChoicePill(
              label: v.name,
              mono: true,
              height: 40,
              selected: v == selected,
              onTap: () => onTap(v),
            ),
        ],
      );
}

class _AnimationControls extends StatelessWidget {
  const _AnimationControls({required this.state});

  final PlaygroundState state;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final cubit = context.read<PlaygroundCubit>();
    final mono = AppType.mono(12, color: c.muted);

    final slider = Semantics(
      label: 'Duration',
      child: Slider(
        min: 200,
        max: 2000,
        divisions: 18,
        value: state.durationMs.toDouble(),
        label: '${state.durationMs} ms',
        onChanged: (v) => cubit.setDuration(v.round()),
      ),
    );
    final run = PillButton(
      label: 'Run',
      icon: Icons.play_arrow,
      height: 44,
      onPressed: cubit.run,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          label: 'curve',
          child: _Chips(
            values: PlaygroundCurve.values,
            selected: state.curve,
            onTap: cubit.pickCurve,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, box) {
          final row = Row(
            children: [
              ExcludeSemantics(child: Text('duration', style: mono)),
              Expanded(child: slider),
              SizedBox(
                width: 64,
                child: Text('${state.durationMs} ms',
                    style: AppType.mono(13, color: c.text)),
              ),
            ],
          );
          if (box.maxWidth < 400) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [row, const SizedBox(height: 12), run],
            );
          }
          return Row(children: [
            Expanded(child: row),
            const SizedBox(width: 20),
            run,
          ]);
        }),
        const SizedBox(height: 20),
        _BallTrack(state: state),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, box) {
          final graph = Semantics(
            image: true,
            label: 'Graph of Curves.${state.curve.name} from 0 to 1 over time',
            child: CustomPaint(
              size: const Size(240, 132),
              painter: _CurveGraphPainter(
                curve: state.curve.curve,
                axis: c.line,
                guide: c.muted,
                stroke: c.accentText,
                labelStyle: AppType.mono(10, color: c.muted),
              ),
            ),
          );
          final note = Text(state.curve.note,
              style: AppType.body(14, height: 1.55, color: c.muted));
          if (box.maxWidth < 240 + 24 + 200) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [graph, const SizedBox(height: 16), note],
            );
          }
          return Row(children: [
            graph,
            const SizedBox(width: 24),
            Expanded(child: note),
          ]);
        }),
      ],
    );
  }
}

class _BallTrack extends StatelessWidget {
  const _BallTrack({required this.state});

  final PlaygroundState state;

  static const double _ball = 72;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final ring = CustomPaint(
      size: const Size.square(_ball),
      painter: _DashedOutlinePainter(
          color: c.muted.withValues(alpha: 0.6), radius: _ball / 2),
    );
    return ExcludeSemantics(
      child: Container(
        height: 180,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: c.surface2, borderRadius: BorderRadius.circular(20)),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned(
                left: 24,
                // Room on the right for the curves that overshoot.
                right: box.maxWidth * 0.3,
                top: 180 / 2 - 40,
                height: _ball,
                child: Stack(
                  children: [
                    Align(alignment: Alignment.centerLeft, child: ring),
                    Align(alignment: Alignment.centerRight, child: ring),
                    AnimatedAlign(
                      alignment: state.atEnd
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      duration: Duration(milliseconds: state.durationMs),
                      curve: state.curve.curve,
                      child: Container(
                        width: _ball,
                        height: _ball,
                        decoration: BoxDecoration(
                          color: c.accent,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x80000000),
                                offset: Offset(0, 12),
                                blurRadius: 28,
                                spreadRadius: -12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 20,
                bottom: 14,
                child: Text(
                    'Alignment.${state.atEnd ? 'centerRight' : 'centerLeft'}',
                    style: AppType.mono(12, color: c.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LayoutControls extends StatelessWidget {
  const _LayoutControls({required this.state});

  final PlaygroundState state;

  static const _crossOptions = [
    CrossAxisAlignment.start,
    CrossAxisAlignment.center,
    CrossAxisAlignment.end,
    CrossAxisAlignment.stretch,
  ];

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final cubit = context.read<PlaygroundCubit>();
    final isRow = state.direction == Axis.horizontal;
    final stretch = state.cross == CrossAxisAlignment.stretch;
    final widgetName = isRow ? 'Row' : 'Column';
    final fills = [(c.accent, c.onAccent), (c.text, c.bg), (c.muted, c.bg)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          label: 'widget',
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (axis, name) in const [
              (Axis.horizontal, 'Row'),
              (Axis.vertical, 'Column'),
            ])
              ChoicePill(
                label: name,
                mono: true,
                height: 40,
                selected: state.direction == axis,
                onTap: () => cubit.setDirection(axis),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'mainAxisAlignment',
          child: _Chips(
            values: MainAxisAlignment.values,
            selected: state.main,
            onTap: cubit.setMain,
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'crossAxisAlignment',
          child: _Chips(
            values: _crossOptions,
            selected: state.cross,
            onTap: cubit.setCross,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          image: true,
          label: '$widgetName with MainAxisAlignment.${state.main.name} '
              'and CrossAxisAlignment.${state.cross.name}',
          child: ExcludeSemantics(
            child: CustomPaint(
              foregroundPainter:
                  _DashedOutlinePainter(color: c.muted, radius: 12, inset: 8),
              child: Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: c.surface2, borderRadius: BorderRadius.circular(20)),
                // The real widget, with the chosen alignments.
                child: Flex(
                  direction: state.direction,
                  mainAxisAlignment: state.main,
                  crossAxisAlignment: state.cross,
                  children: [
                    for (final (i, (bg, fg)) in fills.indexed)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        width: isRow
                            ? 56
                            : (stretch ? null : const [72.0, 120.0, 168.0][i]),
                        height: isRow
                            ? (stretch ? null : const [48.0, 84.0, 120.0][i])
                            : 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: bg, borderRadius: BorderRadius.circular(12)),
                        child: Text('${i + 1}',
                            style: AppType.mono(13,
                                weight: FontWeight.w500, color: fg)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeControls extends StatelessWidget {
  const _ThemeControls();

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final theme = context.watch<ThemeBloc>().state;
    final bloc = context.read<ThemeBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          label: 'seedColor',
          child: Semantics(
            label: 'Seed colour',
            container: true,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final seed in Seed.values)
                  _Swatch(
                    seed: seed,
                    selected: seed == theme.seed,
                    onTap: () => bloc.add(SeedChangedEvent(seed)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'themeMode',
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final mode in const [ThemeMode.light, ThemeMode.dark])
              ChoicePill(
                label: 'ThemeMode.${mode.name}',
                mono: true,
                height: 40,
                selected: theme.themeMode == mode,
                onTap: () => bloc.add(ThemeChangedEvent(mode)),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: c.surface2, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _ThemedWidgets(),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: 0.62,
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
                color: c.accentText,
                backgroundColor: c.line,
                semanticsLabel: 'Sample progress',
              ),
              const SizedBox(height: 16),
              Text(
                  'This seed now themes the whole page, including the phone '
                  'at the top.',
                  style: AppType.body(14, height: 1.55, color: c.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatefulWidget {
  const _Swatch(
      {required this.seed, required this.selected, required this.onTap});

  final Seed seed;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Swatch> createState() => _SwatchState();
}

class _SwatchState extends State<_Swatch> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    // A ring with a gap when selected or focused, a hairline otherwise.
    final ring = widget.selected || _focused;
    return Tooltip(
      message: widget.seed.label,
      child: Semantics(
        selected: widget.selected,
        label: '${widget.seed.label} seed',
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (focused) => setState(() => _focused = focused),
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: widget.seed.accent,
              shape: BoxShape.circle,
              boxShadow: ring
                  ? [
                      BoxShadow(
                          color: _focused ? c.accentText : c.text,
                          spreadRadius: 5),
                      BoxShadow(color: c.surface, spreadRadius: 3),
                    ]
                  : [BoxShadow(color: c.line, spreadRadius: 1)],
            ),
          ),
        ),
      ),
    );
  }
}

/// Real Material widgets in the chosen colours. They work: the chip and the
/// switch toggle.
class _ThemedWidgets extends StatefulWidget {
  const _ThemedWidgets();

  @override
  State<_ThemedWidgets> createState() => _ThemedWidgetsState();
}

class _ThemedWidgetsState extends State<_ThemedWidgets> {
  bool _chip = true;
  bool _switch = true;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final label = AppType.roboto(14, weight: FontWeight.w500);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            backgroundColor: c.accent,
            foregroundColor: c.onAccent,
            textStyle: label,
            minimumSize: const Size(0, 40),
          ),
          child: const Text('FilledButton'),
        ),
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            foregroundColor: c.accentText,
            side: BorderSide(color: c.accentText),
            textStyle: label,
            minimumSize: const Size(0, 40),
          ),
          child: const Text('OutlinedButton'),
        ),
        FilterChip(
          label: const Text('FilterChip'),
          selected: _chip,
          onSelected: (v) => setState(() => _chip = v),
          labelStyle: AppType.roboto(13,
              weight: FontWeight.w500, color: _chip ? c.onAccent : c.text),
          selectedColor: c.accent,
          checkmarkColor: c.onAccent,
          backgroundColor: Colors.transparent,
          side: BorderSide(color: _chip ? c.accent : c.line),
        ),
        Switch(
          value: _switch,
          onChanged: (v) => setState(() => _switch = v),
          activeTrackColor: c.accent,
          activeThumbColor: c.onAccent,
        ),
      ],
    );
  }
}

class _CodePanel extends StatefulWidget {
  const _CodePanel({required this.state});

  final PlaygroundState state;

  @override
  State<_CodePanel> createState() => _CodePanelState();
}

class _CodePanelState extends State<_CodePanel> {
  static const _bg = Color(0xFF0E1013);
  static const _border = Color(0xFF23272D);
  static const _colors = {
    TokenKind.keyword: Color(0xFFC792EA),
    TokenKind.type: Color(0xFF82AAFF),
    TokenKind.plain: Color(0xFFE6E1D6),
    TokenKind.value: Color(0xFFD4F25A),
    TokenKind.number: Color(0xFFF78C6C),
    TokenKind.punctuation: Color(0xFF8B93A1),
  };

  /// Null until a copy is tried, then whether it worked, for 1.8 s.
  bool? _copied;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy(String text) async {
    final ok = await context.read<LinkService>().copy(text);
    if (!mounted) return;
    setState(() => _copied = ok);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1800),
        () => mounted ? setState(() => _copied = null) : null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeBloc>().state;
    final code =
        playgroundCode(widget.state, dark: theme.isDark, seed: theme.seed);
    final style = AppType.mono(13.5, height: 1.75);

    return InspectFrame(
      label: 'SelectableText.rich(TextSpan)',
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: _border))),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                          color: Color(0xFF3A3F46), shape: BoxShape.circle),
                    ),
                  ],
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(code.file,
                        style:
                            AppType.mono(12, color: const Color(0xFFA9B0BB))),
                  ),
                  TextButton(
                    onPressed: () => _copy(codeText(code.lines)),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: const Color(0xFF161A1E),
                      foregroundColor: const Color(0xFFE6E1D6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Color(0xFF2E333A)),
                      ),
                    ),
                    child: Text(
                        switch (_copied) {
                          true => AppStrings.copied,
                          false => AppStrings.copyFailed,
                          null => 'Copy',
                        },
                        style:
                            AppType.mono(12, color: const Color(0xFFE6E1D6))),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 20, 20, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var n = 1; n <= code.lines.length; n++)
                          SizedBox(
                            width: 30,
                            child: Text('$n',
                                textAlign: TextAlign.end,
                                style: style.copyWith(
                                    color: const Color(0xFF7A818C))),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  SelectableText.rich(
                    TextSpan(
                      style: style,
                      children: [
                        for (final (i, line) in code.lines.indexed) ...[
                          if (i > 0) const TextSpan(text: '\n'),
                          for (final (text, kind) in line)
                            TextSpan(
                                text: text,
                                style: TextStyle(color: _colors[kind])),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashed rounded outline, [inset] inside the painted area.
class _DashedOutlinePainter extends CustomPainter {
  const _DashedOutlinePainter(
      {required this.color, required this.radius, this.inset = 0.75});

  final Color color;
  final double radius;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(inset), Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutlinePainter old) =>
      old.color != color || old.radius != radius || old.inset != inset;
}

/// The curve's value over time, sampled from [Curve.transform].
class _CurveGraphPainter extends CustomPainter {
  const _CurveGraphPainter({
    required this.curve,
    required this.axis,
    required this.guide,
    required this.stroke,
    required this.labelStyle,
  });

  final Curve curve;
  final Color axis;
  final Color guide;
  final Color stroke;
  final TextStyle labelStyle;

  // Drawn in the design's 240 × 132 box; the y of 0 and 1.
  static const double _left = 10, _width = 220, _zero = 118, _one = 38;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = axis
      ..strokeWidth = 1;
    canvas
      ..drawLine(const Offset(_left, _zero), const Offset(230, _zero), line)
      ..drawLine(const Offset(_left, 10), const Offset(_left, _zero), line);

    final dash = Paint()
      ..color = guide
      ..strokeWidth = 1;
    for (var x = _left; x < 230; x += 8) {
      canvas.drawLine(Offset(x, _one), Offset(x + 4, _one), dash);
    }

    final path = Path();
    for (var i = 0; i <= 80; i++) {
      final t = i / 80;
      final p = Offset(
          _left + t * _width, _zero - curve.transform(t) * (_zero - _one));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round);

    void label(String text, Offset at) {
      final tp = TextPainter(
          text: TextSpan(text: text, style: labelStyle),
          textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(canvas, at);
      tp.dispose();
    }

    label('1.0', const Offset(14, 24));
    label('time', const Offset(200, 120));
  }

  @override
  bool shouldRepaint(_CurveGraphPainter old) =>
      old.curve != curve ||
      old.axis != axis ||
      old.guide != guide ||
      old.stroke != stroke;
}
