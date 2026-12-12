import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/inspect/inspect_cubit.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/modules/personal/bloc/device_preview_cubit.dart';

import 'fakes.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // Hosting serves index.html for a missing file, so a missing CV would
  // open the site again instead of failing.
  test('the CV that Download CV opens ships with the site', () {
    expect(File('web/${LinkService.cvFile}').existsSync(), isTrue);
  });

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

      // With Inspect on, every tag must fit its widget too.
      tester.element(find.text('Toolbox')).read<InspectCubit>().toggle();
      await tester.pump();

      expect(find.text('Get in touch'), findsWidgets);
      expect(find.text('Toolbox'), findsOneWidget);
      expect(find.text('Download CV'), findsNWidgets(2)); // hero, contact
      expect(find.text('Experience'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  // The test font draws every glyph 1em wide; at half scale the logo is
  // narrower than the room it has, as with the real font.
  testWidgets('header controls line up with the content edge', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(PortfolioApp(
      content: seededRepositories(),
      links: const LinkService(),
      fonts: () async {},
    ));
    await tester.pump(const Duration(seconds: 2));

    final contentRight = 1440 - tester.getRect(find.text('Toolbox')).left;
    final toggle = tester.getRect(find.byType(IconButton).last);
    expect(toggle.right, closeTo(contentRight, 4));
  });

  // A browser can refuse the clipboard write; the button must say so
  // instead of claiming it copied.
  for (final refused in [false, true]) {
    testWidgets(
        'Copy email when the browser ${refused ? 'refuses' : 'allows'}'
        ' the write', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (refused && call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'copy_fail');
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));

      await tester.pumpWidget(PortfolioApp(
        content: seededRepositories(),
        links: const LinkService(),
        fonts: () async {},
      ));
      await tester.pump(const Duration(seconds: 2));

      final button = find.text('Copy email');
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();

      expect(find.text(refused ? "Couldn't copy" : 'Copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Copy email'), findsOneWidget);
    });
  }

  testWidgets('every device tab lays out on both platforms', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PortfolioApp(
      content: seededRepositories(),
      links: const LinkService(),
      fonts: () async {},
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final device = tester.element(find.text('Android').first);
    final cubit = device.read<DevicePreviewCubit>();
    for (final platform in DevicePlatform.values) {
      cubit.showPlatform(platform);
      for (final tab in DeviceTab.values) {
        cubit.showTab(tab);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$platform $tab');
      }
    }

    // The avatar opens the profile.
    cubit.showTab(DeviceTab.home);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('View profile'));
    expect(cubit.state.tab, DeviceTab.profile);

    // Asking every question, then starting over.
    cubit.showTab(DeviceTab.chat);
    await tester.pump();
    final replies = (doc('Profile/Personal')['chat']['replies'] as List)
        .map((r) => r['label'] as String);
    for (final label in replies) {
      await tester.tap(find.text(label));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Start over'), findsOneWidget);
  });
}
