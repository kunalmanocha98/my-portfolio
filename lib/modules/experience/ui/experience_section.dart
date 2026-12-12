import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/core/widgets/hoverable.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/core/widgets/surface_card.dart';
import 'package:portfolio/modules/experience/bloc/exp_bloc.dart';
import 'package:portfolio/modules/experience/bloc/role_expansion_cubit.dart';
import 'package:portfolio/modules/experience/models/experience_model.dart';

/// Every role as an accordion row.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) => PageSection(
        inspectLabel: 'Column → AnimatedSize',
        child: ContentBuilder<ExpBloc, ExperienceResponse>(
          builder: (context, data) {
            final c = PortfolioColors.of(context);
            final open = context.watch<RoleExpansionCubit>().state;
            final roles = data.experiences;
            final allOpen =
                roles.isNotEmpty && roles.every((r) => open.contains(r.index));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  eyebrow: '04 · ${data.firstYear} – now',
                  title: AppStrings.experienceTitle,
                  trailing: PillButton(
                    label: allOpen
                        ? AppStrings.collapseAll
                        : AppStrings.expandAll,
                    variant: PillVariant.ghost,
                    height: 44,
                    onPressed: () {
                      final cubit = context.read<RoleExpansionCubit>();
                      allOpen
                          ? cubit.collapseAll()
                          : cubit.expandAll(roles.map((r) => r.index));
                    },
                  ),
                ),
                const SizedBox(height: 32),
                DecoratedBox(
                  decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line))),
                  child: Column(
                    children: [
                      for (final role in roles)
                        _RoleRow(role: role, open: open.contains(role.index)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.role, required this.open});

  final ExperienceItem role;
  final bool open;

  static const double _dateWidth = 180;
  static const double _dateGap = 24;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final motion = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 250);
    final indent = context.viewportWidth >= Breakpoints.navCollapse
        ? _dateWidth + _dateGap
        : 0.0;

    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: Hoverable(
              cursor: SystemMouseCursors.click,
              builder: (context, hovered) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    context.read<RoleExpansionCubit>().toggle(role.index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LayoutBuilder(builder: (context, constraints) {
                          final date = SizedBox(
                            width: _dateWidth,
                            child: Text('${role.fromDate} – ${role.toDate}',
                                style: AppType.mono(13,
                                    height: 1.9, color: c.muted)),
                          );
                          final title = _RoleTitle(role: role, hovered: hovered);
                          if (constraints.maxWidth >=
                              _dateWidth + _dateGap + 280) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                date,
                                const SizedBox(width: _dateGap),
                                Expanded(child: title),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [date, const SizedBox(height: 8), title],
                          );
                        }),
                      ),
                      const SizedBox(width: 16),
                      AnimatedRotation(
                        turns: open ? 0.125 : 0,
                        duration: motion,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: c.line),
                          ),
                          child: Icon(Icons.add, size: 16, color: c.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: motion,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: !open
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: EdgeInsets.only(left: indent, bottom: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: Text(role.summary,
                                style: AppType.body(16,
                                    height: 1.65, color: c.muted)),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [for (final t in role.tags) TagChip(t)],
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleTitle extends StatelessWidget {
  const _RoleTitle({required this.role, required this.hovered});

  final ExperienceItem role;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: AppType.display(context.fluid(20, 2.2, 26),
              height: 1.2, color: hovered ? c.accentText : c.text),
          child: Text(role.designation),
        ),
        const SizedBox(height: 4),
        Text('${role.name}, ${role.location}',
            style: AppType.body(15, color: c.muted)),
      ],
    );
  }
}
