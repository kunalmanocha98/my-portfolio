import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/inspect/inspect_frame.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return InspectFrame(
      label: 'SafeArea → Wrap',
      child: DecoratedBox(
        decoration:
            BoxDecoration(border: Border(top: BorderSide(color: c.line))),
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: Breakpoints.maxContent),
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: context.gutter, vertical: 24),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    Text(
                        '© ${DateTime.now().year} ${AppStrings.appName} · '
                        '${AppStrings.builtWith}',
                        style: AppType.body(14, color: c.muted)),
                    TextLink(
                      label: AppStrings.backToTop,
                      icon: Icons.arrow_upward,
                      style: AppType.body(14, color: c.muted),
                      onTap: () => context.read<SectionNavigator>().scrollTo(
                          SiteSection.top,
                          animate: !context.reduceMotion),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
