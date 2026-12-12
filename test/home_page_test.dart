import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/services/link_service.dart';

import 'fakes.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // The design's three boards: phone, tablet, desktop.
  for (final width in [390.0, 834.0, 1440.0]) {
    testWidgets('whole page lays out without overflow at $width',
        (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(PortfolioApp(
        content: seededRepositories(),
        links: const LinkService(),
        fonts: () async {},
      ));
      // Content arrives, the loader's minimum display passes, it fades out.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Get in touch'), findsWidgets);
      expect(find.text('Toolbox'), findsOneWidget);
      expect(find.text('Experience'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
