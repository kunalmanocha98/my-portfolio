import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/inspect/inspect_cubit.dart';
import 'package:portfolio/core/inspect/inspect_frame.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/hoverable.dart';
import 'package:portfolio/modules/theme/bloc/theme_bloc.dart';
import 'package:portfolio/modules/theme/event/theme_event.dart';

const _navTargets = [
  (AppStrings.navWork, SiteSection.work),
  (AppStrings.navPlayground, SiteSection.playground),
  (AppStrings.navExperience, SiteSection.experience),
  (AppStrings.navContact, SiteSection.contact),
];

/// Pinned, translucent header. Below [Breakpoints.navCollapse] the links move
/// into a menu that opens under the bar.
class SiteHeader extends StatefulWidget {
  const SiteHeader({super.key});

  @override
  State<SiteHeader> createState() => _SiteHeaderState();
}

class _SiteHeaderState extends State<SiteHeader> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final width = context.viewportWidth;
    final compact = width < Breakpoints.navCollapse;
    final menuOpen = compact && _menuOpen;
    final navigator = context.read<SectionNavigator>();

    void go(SiteSection section) {
      setState(() => _menuOpen = false);
      navigator.scrollTo(section, animate: !context.reduceMotion);
    }

    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      toolbarHeight: 68,
      titleSpacing: 0,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: c.bg.withValues(alpha: 0.84),
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: c.line)),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: const SizedBox.expand(),
        ),
      ),
      title: InspectFrame(
        label: 'SliverAppBar(pinned: true)',
        child: // Ink paints on this layer, above the bar's blur.
            Material(
          type: MaterialType.transparency,
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: Breakpoints.maxContent),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: context.gutter),
                child: Row(
                  children: [
                    // The logo gives way first when the bar is tight, e.g. at
                    // large text sizes on a phone.
                    // Takes the free space, so the controls sit at the right
                    // edge; shrinks before they overflow.
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Semantics(
                          link: true,
                          label: '${AppStrings.appName}, back to top',
                          child: InkWell(
                            onTap: () => go(SiteSection.top),
                            borderRadius: BorderRadius.circular(6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(AppStrings.appName,
                                  style: AppType.logo(32, color: c.text)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!compact) ...[
                      for (final (label, section) in _navTargets)
                        Padding(
                          padding: const EdgeInsets.only(left: 26),
                          child:
                              _NavLink(label: label, onTap: () => go(section)),
                        ),
                      const SizedBox(width: 24),
                    ],
                    _InspectButton(
                        showLabel: width >= Breakpoints.inspectLabel),
                    const SizedBox(width: 8),
                    Builder(builder: (context) {
                      final dark =
                          Theme.of(context).brightness == Brightness.dark;
                      return CircleIconButton(
                        icon: dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        tooltip: dark
                            ? 'Switch to light theme'
                            : 'Switch to dark theme',
                        onPressed: () => context
                            .read<ThemeBloc>()
                            .add(const ThemeToggleEvent()),
                      );
                    }),
                    if (compact) ...[
                      const SizedBox(width: 8),
                      CircleIconButton(
                        icon: menuOpen ? Icons.close : Icons.menu,
                        tooltip: menuOpen ? 'Close menu' : 'Open menu',
                        onPressed: () => setState(() => _menuOpen = !_menuOpen),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottom: menuOpen
          ? PreferredSize(
              preferredSize: Size.fromHeight(_navTargets.length * 57.0 + 24),
              child: _MobileMenu(onSelect: go),
            )
          : null,
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Semantics(
      link: true,
      child: Hoverable(
        cursor: SystemMouseCursors.click,
        builder: (context, hovered) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppType.body(15,
                  weight: FontWeight.w500,
                  color: hovered ? c.accentText : c.text),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

class _InspectButton extends StatelessWidget {
  const _InspectButton({required this.showLabel});

  final bool showLabel;

  static const _blue = Color(0xFF4FA8FF);

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final on = context.watch<InspectCubit>().state;
    final fg = on ? const Color(0xFF04101F) : c.text;
    return Tooltip(
      message: 'Inspect mode: show the Flutter widget behind each section',
      child: Semantics(
        button: true,
        toggled: on,
        child: TextButton(
          onPressed: context.read<InspectCubit>().toggle,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            backgroundColor: on ? _blue : c.surface,
            foregroundColor: fg,
            shape: StadiumBorder(side: BorderSide(color: on ? _blue : c.line)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.code, size: 18),
              if (showLabel) ...[
                const SizedBox(width: 8),
                Text(AppStrings.inspect,
                    style:
                        AppType.body(14, weight: FontWeight.w600, color: fg)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileMenu extends StatelessWidget {
  const _MobileMenu({required this.onSelect});

  final void Function(SiteSection section) onSelect;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (label, section)) in _navTargets.indexed)
            InkWell(
              onTap: () => onSelect(section),
              child: Container(
                height: 57,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: i < _navTargets.length - 1
                      ? Border(bottom: BorderSide(color: c.line))
                      : null,
                ),
                child: Text(label,
                    style: AppType.display(22, weight: FontWeight.w500, em: 0)),
              ),
            ),
        ],
      ),
    );
  }
}
