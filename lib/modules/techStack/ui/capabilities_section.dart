import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/auto_grid.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/core/widgets/surface_card.dart';
import 'package:portfolio/modules/experience/bloc/role_expansion_cubit.dart';
import 'package:portfolio/modules/techStack/bloc/tech_bloc.dart';
import 'package:portfolio/modules/techStack/model/tech_stack_model.dart';

/// "What I build": capability cards and the filterable toolbox.
class CapabilitiesSection extends StatelessWidget {
  const CapabilitiesSection({super.key});

  @override
  Widget build(BuildContext context) => PageSection(
        inspectLabel: 'LayoutBuilder → AutoGrid',
        child: ContentBuilder<TechBloc, TechStackResponse>(
          builder: (context, tech) {
            final wide = context.viewportWidth >= Breakpoints.featureSpan;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                    eyebrow: AppStrings.capabilitiesEyebrow,
                    title: AppStrings.capabilitiesTitle),
                const SizedBox(height: 40),
                AutoGrid(
                  minItemWidth: 320,
                  spans: [
                    for (final cap in tech.capabilities)
                      cap.featured && wide ? 2 : 1,
                  ],
                  children: [
                    for (final cap in tech.capabilities)
                      _CapabilityCard(capability: cap),
                  ],
                ),
                const SizedBox(height: 56),
                _Toolbox(tech: tech),
              ],
            );
          },
        ),
      );
}

const _icons = {
  'phone': Icons.devices_outlined,
  'video': Icons.videocam_outlined,
  'shield': Icons.verified_user_outlined,
  'cart': Icons.shopping_cart_outlined,
  'code': Icons.code,
};

class _CapabilityCard extends StatelessWidget {
  const _CapabilityCard({required this.capability});

  final Capability capability;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final cap = capability;
    return SurfaceCard(
      lift: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cap.featured ? c.accent : c.surface2,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icons[cap.icon] ?? Icons.code,
                    size: 24, color: cap.featured ? c.onAccent : c.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(cap.tags,
                    textAlign: TextAlign.end,
                    style: AppType.mono(12, color: c.muted)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(cap.title,
              style: AppType.display(cap.featured ? 26 : 24, height: 1.2)),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(cap.description,
                style: AppType.body(16, height: 1.6, color: c.muted)),
          ),
          if (cap.metrics.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 32,
              runSpacing: 12,
              children: [
                for (final m in cap.metrics)
                  MetricStat(value: m.value, label: m.label),
              ],
            ),
          ],
          const Spacer(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line))),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: '${AppStrings.where} ',
                        style: TextStyle(color: c.muted)),
                    TextSpan(text: cap.where),
                  ]),
                  style: AppType.body(14, height: 1.5),
                ),
                TextLink(
                  label: AppStrings.seeRole,
                  icon: Icons.arrow_forward,
                  onTap: () {
                    context.read<RoleExpansionCubit>().expand(cap.roleIndex);
                    context.read<SectionNavigator>().scrollTo(
                        SiteSection.experience,
                        animate: !context.reduceMotion);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Toolbox extends StatefulWidget {
  const _Toolbox({required this.tech});

  final TechStackResponse tech;

  @override
  State<_Toolbox> createState() => _ToolboxState();
}

class _ToolboxState extends State<_Toolbox> {
  static const _all = 'All';
  String _filter = _all;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final items = widget.tech.list;
    final shown = _filter == _all
        ? items
        : items.where((t) => t.category == _filter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 32,
          runSpacing: 20,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppStrings.toolbox, style: AppType.display(28)),
                const SizedBox(height: 8),
                Text('Showing ${shown.length} of ${items.length}',
                    style: AppType.mono(12, color: c.muted)),
              ],
            ),
            Semantics(
              label: 'Filter the toolbox',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in [_all, ...widget.tech.categories])
                    ChoicePill(
                      label: category,
                      count: category == _all
                          ? items.length
                          : items.where((t) => t.category == category).length,
                      selected: _filter == category,
                      onTap: () => setState(() => _filter = category),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: AutoGrid(
            key: ValueKey(_filter),
            minItemWidth: 150,
            spacing: 12,
            fit: false,
            stretch: false,
            spans: [for (final t in shown) t.primary ? 2 : 1],
            children: [for (final t in shown) _ToolTile(item: t)],
          ),
        ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.item});

  final TechStackItem item;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final fg = item.primary ? c.onAccent : c.text;
    return SurfaceCard(
      lift: true,
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      color: item.primary ? c.accent : c.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.name, style: AppType.display(19, em: -0.01, color: fg)),
          const SizedBox(height: 4),
          Opacity(
            opacity: 0.8,
            child: Text(item.note ?? item.category,
                style: AppType.mono(12, color: fg)),
          ),
        ],
      ),
    );
  }
}
