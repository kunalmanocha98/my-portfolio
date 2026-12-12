import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Flutter counterpart of CSS `repeat(auto-fit, minmax(min, 1fr))`: as many
/// equal columns as fit at [minItemWidth], items may span several columns,
/// and with [stretch] every item in a row takes the row's height.
class AutoGrid extends StatelessWidget {
  const AutoGrid({
    super.key,
    required this.minItemWidth,
    required this.children,
    this.spans,
    this.spacing = 20,
    this.runSpacing,
    this.fit = true,
    this.stretch = true,
  });

  final double minItemWidth;
  final List<Widget> children;

  /// Columns each child spans; defaults to 1.
  final List<int>? spans;
  final double spacing;
  final double? runSpacing;

  /// auto-fit: when the items don't fill a row, they grow to fill it.
  /// Without it (auto-fill), empty columns are kept.
  final bool fit;
  final bool stretch;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final minWidth = math.min(minItemWidth, width);
          var columns =
              math.max(1, ((width + spacing) / (minWidth + spacing)).floor());
          final spanOf = [
            for (var i = 0; i < children.length; i++)
              math.min(spans?[i] ?? 1, columns),
          ];
          final totalSpan = spanOf.fold(0, (a, b) => a + b);
          if (fit && totalSpan > 0 && totalSpan < columns) columns = totalSpan;
          final cell = (width - spacing * (columns - 1)) / columns;

          final rows = <List<int>>[[]];
          var used = 0;
          for (var i = 0; i < children.length; i++) {
            if (used + spanOf[i] > columns && rows.last.isNotEmpty) {
              rows.add([]);
              used = 0;
            }
            rows.last.add(i);
            used += spanOf[i];
          }

          Widget buildRow(List<int> row) {
            final cells = <Widget>[];
            for (final i in row) {
              if (cells.isNotEmpty) cells.add(SizedBox(width: spacing));
              cells.add(SizedBox(
                width: cell * spanOf[i] + spacing * (spanOf[i] - 1),
                child: children[i],
              ));
            }
            final r = Row(
              crossAxisAlignment: stretch
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.start,
              children: cells,
            );
            return stretch ? IntrinsicHeight(child: r) : r;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) SizedBox(height: runSpacing ?? spacing),
                buildRow(row),
              ],
            ],
          );
        },
      );
}
