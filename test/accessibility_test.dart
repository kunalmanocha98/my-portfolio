import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/modules/theme/bloc/theme_bloc.dart';
import 'package:portfolio/modules/theme/event/theme_event.dart';

import 'fakes.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('every tap target has a label ($mode)',
        (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1440, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(PortfolioApp(
        content: seededRepositories(),
        links: const LinkService(),
        fonts: () async {},
      ));
      await tester.pump(const Duration(seconds: 2));
      tester
          .element(find.text('Toolbox'))
          .read<ThemeBloc>()
          .add(ThemeChangedEvent(mode));
      await tester.pump(const Duration(seconds: 1));

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  // Text colours against the backgrounds they sit on, for every seed in both
  // modes. WCAG AA: 4.5:1 for body text.
  test('token pairs meet 4.5:1 contrast', () {
    double ratio(Color a, Color b) {
      final (l1, l2) = (a.computeLuminance(), b.computeLuminance());
      return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05);
    }

    final failures = <String>[];
    for (final seed in Seed.values) {
      for (final (mode, c) in [
        ('dark', PortfolioColors.dark(seed)),
        ('light', PortfolioColors.light(seed)),
      ]) {
        for (final (name, fg, bg) in [
          ('text/bg', c.text, c.bg),
          ('text/surface2', c.text, c.surface2),
          ('muted/bg', c.muted, c.bg),
          ('muted/surface', c.muted, c.surface),
          ('muted/surface2', c.muted, c.surface2),
          ('accentText/bg', c.accentText, c.bg),
          ('accentText/surface', c.accentText, c.surface),
          ('onAccent/accent', c.onAccent, c.accent),
          ('bg/text', c.bg, c.text),
        ]) {
          final r = ratio(fg, bg);
          if (r < 4.5) {
            failures.add('${seed.name} $mode $name ${r.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(failures, isEmpty);
  });
}
