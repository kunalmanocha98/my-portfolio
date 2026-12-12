import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/auto_grid.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/modules/personal/bloc/personal_bloc.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';
import 'package:portfolio/modules/personal/ui/device_preview.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  static const double _deviceWidth = 320;

  @override
  Widget build(BuildContext context) {
    return PageSection(
      inspectLabel:
          'LayoutBuilder → Flex(direction: wide ? horizontal : vertical)',
      top: context.fluid(40, 6, 88),
      bottom: context.fluid(48, 6, 72),
      child: ContentBuilder<PersonalBloc, PersonalDetailsResponse>(
        builder: (context, personal) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(builder: (context, constraints) {
              final gap = context.fluid(32, 5, 72);
              // Device beside the intro when both fit, under it otherwise.
              final wide = constraints.maxWidth >= 360 + gap + _deviceWidth;
              final intro = _Intro(personal: personal);
              return Flex(
                direction: wide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (wide) Expanded(child: intro) else intro,
                  SizedBox(width: gap, height: gap),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _deviceWidth),
                    child: DevicePreview(personal: personal),
                  ),
                ],
              );
            }),
            SizedBox(height: context.fluid(48, 6, 72)),
            _Stats(personal: personal),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.personal});

  final PersonalDetailsResponse personal;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final links = context.read<LinkService>();
    final cv = personal.cv;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(personal.eyebrow),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '${personal.headline} '),
              TextSpan(
                  text: personal.headlineAccent,
                  style: TextStyle(color: c.accentText)),
            ]),
            style: AppType.display(context.fluid(44, 6, 80),
                em: -0.035, height: 1),
          ),
        ),
        const SizedBox(height: 26),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(personal.description,
              style: AppType.body(context.fluid(17, 1.5, 19),
                  height: 1.6, color: c.muted)),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            PillButton(
              label: AppStrings.getInTouch,
              icon: Icons.arrow_forward,
              onPressed: () => context.read<SectionNavigator>().scrollTo(
                  SiteSection.contact,
                  animate: !context.reduceMotion),
            ),
            if (cv != null)
              PillButton(
                label: AppStrings.downloadCV,
                icon: Icons.download,
                variant: PillVariant.ghost,
                onPressed: () => links.openCv(cv.cvPath),
              ),
          ],
        ),
        const SizedBox(height: 26),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(Icons.touch_app_outlined,
                    size: 18, color: c.accentText),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(AppStrings.demoHint,
                    style: AppType.body(14, height: 1.55, color: c.muted)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.personal});

  final PersonalDetailsResponse personal;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: AutoGrid(
        minItemWidth: 150,
        spacing: 0,
        stretch: false,
        children: [
          for (final stat in personal.stats)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stat.value,
                      style: AppType.display(context.fluid(32, 3.4, 44),
                          em: -0.03, height: 1)),
                  const SizedBox(height: 6),
                  Text(stat.label,
                      style: AppType.body(14, height: 1.4, color: c.muted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
