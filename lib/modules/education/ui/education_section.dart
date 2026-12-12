import 'package:flutter/material.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/auto_grid.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/core/widgets/surface_card.dart';
import 'package:portfolio/modules/education/bloc/education_bloc.dart';
import 'package:portfolio/modules/education/model/education_model.dart';

class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final v = context.fluid(40, 5, 64);
    return PageSection(
      inspectLabel: 'LayoutBuilder → AutoGrid',
      top: v,
      bottom: v,
      child: ContentBuilder<EducationBloc, EducationalResponse>(
        builder: (context, data) {
          final c = PortfolioColors.of(context);
          final degrees = data.educationalDetails;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                eyebrow:
                    '05 · ${degrees.length} degree${degrees.length == 1 ? '' : 's'}',
                title: AppStrings.educationTitle,
              ),
              const SizedBox(height: 32),
              AutoGrid(
                minItemWidth: 360,
                children: [
                  for (final d in degrees)
                    SurfaceCard(
                      lift: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${d.fromDate} – ${d.toDate}',
                              style: AppType.mono(12, color: c.muted)),
                          const SizedBox(height: 10),
                          Text(d.name,
                              style: AppType.display(24, height: 1.2)),
                          const SizedBox(height: 10),
                          Text('${d.institution}, ${d.location}',
                              style: AppType.body(15, weight: FontWeight.w500)),
                          const SizedBox(height: 10),
                          Text(d.summary,
                              style: AppType.body(15,
                                  height: 1.55, color: c.muted)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
