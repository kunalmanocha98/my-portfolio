import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/modules/playground/bloc/playground_cubit.dart';
import 'package:portfolio/modules/playground/ui/playground_code.dart';
import 'package:portfolio/modules/theme/bloc/theme_bloc.dart';

import 'fakes.dart';

void main() {
  test('code follows the playground settings', () {
    final cubit = PlaygroundCubit()
      ..pickCurve(PlaygroundCurve.bounceOut)
      ..setDuration(1200)
      ..run();
    var code = playgroundCode(cubit.state, dark: true, seed: Seed.lime);
    expect(code.file, 'animation.dart');
    expect(codeText(code.lines), contains('Alignment.centerRight'));
    expect(codeText(code.lines), contains('milliseconds: 1200'));
    expect(codeText(code.lines), contains('Curves.bounceOut'));

    cubit
      ..showTab(PlaygroundTab.layout)
      ..setDirection(Axis.vertical)
      ..setMain(MainAxisAlignment.spaceEvenly);
    code = playgroundCode(cubit.state, dark: true, seed: Seed.lime);
    expect(
        codeText(code.lines),
        startsWith(
            'Column(\n  mainAxisAlignment: MainAxisAlignment.spaceEvenly'));

    cubit.showTab(PlaygroundTab.theme);
    code = playgroundCode(cubit.state, dark: false, seed: Seed.sky);
    expect(codeText(code.lines), contains('ThemeMode.light'));
    expect(codeText(code.lines), contains('Color(0xFF7CC8FF)'));
  });

  testWidgets('every playground tab and alignment lays out on a phone',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PortfolioApp(
      content: seededRepositories(),
      links: const LinkService(),
      fonts: () async {},
    ));
    await tester.pump(const Duration(seconds: 2));

    final cubit =
        tester.element(find.text('Animation')).read<PlaygroundCubit>();
    for (final curve in PlaygroundCurve.values) {
      cubit
        ..pickCurve(curve)
        ..run();
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull, reason: curve.name);
    }

    cubit.showTab(PlaygroundTab.layout);
    for (final direction in Axis.values) {
      for (final main in MainAxisAlignment.values) {
        for (final cross in const [
          CrossAxisAlignment.start,
          CrossAxisAlignment.center,
          CrossAxisAlignment.end,
          CrossAxisAlignment.stretch,
        ]) {
          cubit
            ..setDirection(direction)
            ..setMain(main)
            ..setCross(cross);
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull,
              reason: '$direction $main $cross');
        }
      }
    }

    cubit.showTab(PlaygroundTab.theme);
    await tester.pump();
    await tester.ensureVisible(find.bySemanticsLabel('Coral seed'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.bySemanticsLabel('Coral seed'));
    await tester.pump(const Duration(seconds: 1));
    final code = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .textSpan!
        .toPlainText();
    expect(code, contains('0xFFFF8A65'));
    expect(tester.element(find.text('Animation')).read<ThemeBloc>().state.seed,
        Seed.coral);
    expect(tester.takeException(), isNull);
  });
}
