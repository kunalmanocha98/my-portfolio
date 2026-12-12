import 'package:flutter/material.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/modules/playground/bloc/playground_cubit.dart';

enum TokenKind { keyword, type, plain, value, number, punctuation }

typedef CodeLine = List<(String, TokenKind)>;

/// The Dart that matches the playground's current settings.
({String file, List<CodeLine> lines}) playgroundCode(
  PlaygroundState s, {
  required bool dark,
  required Seed seed,
}) {
  const k = TokenKind.keyword,
      t = TokenKind.type,
      p = TokenKind.plain,
      v = TokenKind.value,
      n = TokenKind.number,
      x = TokenKind.punctuation;

  switch (s.tab) {
    case PlaygroundTab.animation:
      final align = s.atEnd ? 'centerRight' : 'centerLeft';
      return (
        file: 'animation.dart',
        lines: [
          [('// alignment flips each time you press Run', x)],
          [('AnimatedAlign', t), ('(', x)],
          [('  alignment: ', p), ('Alignment', t), ('.$align', v), (',', x)],
          [
            ('  duration: ', p),
            ('const ', k),
            ('Duration', t),
            ('(', x),
            ('milliseconds: ', p),
            ('${s.durationMs}', n),
            ('),', x)
          ],
          [('  curve: ', p), ('Curves', t), ('.${s.curve.name}', v), (',', x)],
          [('  child: ', p), ('const ', k), ('Ball', t), ('(),', x)],
          [(')', x)],
        ],
      );
    case PlaygroundTab.layout:
      return (
        file: 'layout.dart',
        lines: [
          [(s.direction == Axis.horizontal ? 'Row' : 'Column', t), ('(', x)],
          [
            ('  mainAxisAlignment: ', p),
            ('MainAxisAlignment', t),
            ('.${s.main.name}', v),
            (',', x)
          ],
          [
            ('  crossAxisAlignment: ', p),
            ('CrossAxisAlignment', t),
            ('.${s.cross.name}', v),
            (',', x)
          ],
          [
            ('  children: ', p),
            ('[', x),
            ('box1', p),
            (', ', x),
            ('box2', p),
            (', ', x),
            ('box3', p),
            ('],', x)
          ],
          [(')', x)],
        ],
      );
    case PlaygroundTab.theme:
      final hex =
          '0x${seed.accent.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
      CodeLine seedLine() => [
            ('      seedColor: ', p),
            ('const ', k),
            ('Color', t),
            ('(', x),
            (hex, n),
            ('),', x)
          ];
      return (
        file: 'app.dart',
        lines: [
          [('MaterialApp', t), ('(', x)],
          [
            ('  themeMode: ', p),
            ('ThemeMode', t),
            (dark ? '.dark' : '.light', v),
            (',', x)
          ],
          [('  theme: ', p), ('ThemeData', t), ('(', x)],
          [
            ('    colorScheme: ', p),
            ('ColorScheme', t),
            ('.fromSeed', v),
            ('(', x)
          ],
          seedLine(),
          [('    ),', x)],
          [('  ),', x)],
          [('  darkTheme: ', p), ('ThemeData', t), ('(', x)],
          [
            ('    colorScheme: ', p),
            ('ColorScheme', t),
            ('.fromSeed', v),
            ('(', x)
          ],
          seedLine(),
          [
            ('      brightness: ', p),
            ('Brightness', t),
            ('.dark', v),
            (',', x)
          ],
          [('    ),', x)],
          [('  ),', x)],
          [(')', x)],
        ],
      );
  }
}

String codeText(List<CodeLine> lines) =>
    lines.map((line) => line.map((token) => token.$1).join()).join('\n');
