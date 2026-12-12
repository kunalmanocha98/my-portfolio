import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/core/widgets/surface_card.dart';
import 'package:portfolio/modules/projects/bloc/project_bloc.dart';
import 'package:portfolio/modules/projects/bloc/project_selection_cubit.dart';
import 'package:portfolio/modules/projects/models/project_model.dart';

/// Case studies: a list of projects beside the open one.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) => PageSection(
        inspectLabel: 'Column(tabs) + AnimatedSwitcher',
        child: ContentBuilder<ProjectBloc, ProjectsResponse>(
          builder: (context, data) {
            final projects = data.projects;
            if (projects.isEmpty) return const SizedBox.shrink();
            final selected = context
                .watch<ProjectSelectionCubit>()
                .state
                .clamp(0, projects.length - 1);
            final tabs = _ProjectTabs(projects: projects, selected: selected);
            final panel = AnimatedSwitcher(
              duration: context.reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                          begin: const Offset(0, 0.02), end: Offset.zero)
                      .animate(CurvedAnimation(
                          parent: animation, curve: Curves.easeOutCubic)),
                  child: child,
                ),
              ),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, if (current != null) current],
              ),
              child: _ProjectPanel(
                  key: ValueKey(selected), project: projects[selected]),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                    eyebrow: AppStrings.projectsEyebrow,
                    title: AppStrings.projectsTitle),
                const SizedBox(height: 40),
                LayoutBuilder(builder: (context, constraints) {
                  if (constraints.maxWidth < 260 + 20 + 560) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [tabs, const SizedBox(height: 20), panel],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 260, child: tabs),
                      const SizedBox(width: 20),
                      Expanded(child: panel),
                    ],
                  );
                }),
              ],
            );
          },
        ),
      );
}

class _ProjectTabs extends StatelessWidget {
  const _ProjectTabs({required this.projects, required this.selected});

  final List<ProjectItem> projects;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in projects.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Semantics(
            selected: i == selected,
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => context.read<ProjectSelectionCubit>().select(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: i == selected ? c.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: i == selected ? c.line : Colors.transparent),
                  ),
                  child: Row(
                    children: [
                      Text((i + 1).toString().padLeft(2, '0'),
                          style: AppType.mono(13,
                              color: i == selected ? c.accentText : c.muted)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: AppType.display(19, em: -0.01)),
                            const SizedBox(height: 4),
                            Text(p.subtitle,
                                style: AppType.body(13, color: c.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProjectPanel extends StatelessWidget {
  const _ProjectPanel({super.key, required this.project});

  final ProjectItem project;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final p = project;
    final links = context.read<LinkService>();
    return SurfaceCard(
      radius: 28,
      padding: EdgeInsets.all(context.fluid(24, 4, 40)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 32,
            runSpacing: 20,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Eyebrow(p.category, size: 12),
                  const SizedBox(height: 8),
                  Text(p.name,
                      style: AppType.display(context.fluid(28, 3.4, 40),
                          em: -0.03, height: 1.1)),
                  const SizedBox(height: 8),
                  Text(p.roleLine, style: AppType.body(15, color: c.muted)),
                ],
              ),
              if (p.metrics.isNotEmpty)
                Wrap(
                  spacing: 28,
                  children: [
                    for (final m in p.metrics)
                      MetricStat(
                          value: m.value,
                          label: m.label,
                          valueSize: 30,
                          labelSize: 12),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(p.summary,
                style: AppType.body(17, height: 1.65, color: c.muted)),
          ),
          if (p.diagram.nodes.isNotEmpty) ...[
            const SizedBox(height: 24),
            Eyebrow(p.diagram.title, size: 12, color: c.muted),
            const SizedBox(height: 12),
            _Diagram(diagram: p.diagram),
          ],
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.only(top: 20),
            decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line))),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final t in p.tags) TagChip(t)],
                ),
                Wrap(
                  spacing: 20,
                  children: [
                    for (final l in p.links)
                      TextLink(label: l.label, onTap: () => links.open(l.link)),
                  ],
                ),
              ],
            ),
          ),
          if (p.sourceNote != null) ...[
            const SizedBox(height: 24),
            Text(p.sourceNote!, style: AppType.mono(11, color: c.muted)),
          ],
        ],
      ),
    );
  }
}

/// How the parts of a project connect, as boxes and arrows.
class _Diagram extends StatelessWidget {
  const _Diagram({required this.diagram});

  final ProjectDiagram diagram;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    Widget arrow(IconData icon) => Icon(icon, size: 22, color: c.accentText);
    final children = <Widget>[];
    for (final (i, node) in diagram.nodes.indexed) {
      if (i > 0 && diagram.kind == DiagramKind.chain) {
        children.add(arrow(Icons.swap_horiz));
      }
      if (i == 1 && diagram.kind == DiagramKind.fan) {
        children.add(arrow(Icons.arrow_forward));
      }
      children.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: node.highlighted ? c.accentText : c.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(node.title, style: AppType.body(15, weight: FontWeight.w600)),
            if (node.subtitle != null) ...[
              const SizedBox(height: 2),
              Text(node.subtitle!, style: AppType.mono(11, color: c.muted)),
            ],
          ],
        ),
      ));
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}
