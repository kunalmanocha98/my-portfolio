import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/inspect/inspect_cubit.dart';
import 'package:portfolio/core/theme/app_typography.dart';

const _inspectBlue = Color(0xFF4FA8FF);

/// In Inspect mode, outlines [child] with a dashed line and tags it with
/// [label], the widget that builds it.
class InspectFrame extends StatelessWidget {
  const InspectFrame({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final on = context.watch<InspectCubit>().state;
    if (!on) return child;
    return Stack(
      children: [
        child,
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: _DashedRect())),
        ),
        // Top right; a label wider than the widget is cut with an ellipsis.
        Positioned(
          top: 6,
          right: 6,
          left: 6,
          child: Align(
            alignment: Alignment.topRight,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: _inspectBlue,
                    borderRadius: BorderRadius.circular(6)),
                child: Text(label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.mono(11,
                        weight: FontWeight.w500,
                        color: const Color(0xFF04101F))),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedRect extends CustomPainter {
  const _DashedRect();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _inspectBlue
      ..strokeWidth = 1;
    const dash = 4.0, gap = 3.0;
    void line(Offset a, Offset b) {
      final length = (b - a).distance;
      final dir = (b - a) / length;
      for (double d = 0; d < length; d += dash + gap) {
        canvas.drawLine(
            a + dir * d, a + dir * (d + dash).clamp(0, length), paint);
      }
    }

    final r = Offset.zero & size;
    line(r.topLeft, r.topRight);
    line(r.topRight, r.bottomRight);
    line(r.bottomRight, r.bottomLeft);
    line(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(_DashedRect oldDelegate) => false;
}
