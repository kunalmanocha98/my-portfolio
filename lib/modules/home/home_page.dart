import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/navigation/wheel_scroll_controller.dart';
import 'package:portfolio/modules/home/bloc/home_bloc.dart';
import 'package:portfolio/modules/home/state/home_state.dart';
import 'package:portfolio/modules/personal/ui/hero_section.dart';
import 'package:portfolio/modules/techStack/ui/tech_marquee.dart';
import 'package:portfolio/modules/techStack/ui/capabilities_section.dart';
import 'package:portfolio/modules/projects/ui/projects_section.dart';
import 'package:portfolio/modules/experience/ui/experience_section.dart';
import 'package:portfolio/modules/education/ui/education_section.dart';
import 'package:portfolio/modules/contact/ui/contact_section.dart';
import 'package:portfolio/modules/home/ui/site_footer.dart';
import 'package:portfolio/modules/playground/ui/playground_section.dart';
import 'package:portfolio/modules/home/ui/site_header.dart';
import 'package:portfolio/modules/home/ui/widget_tree_loader.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = WheelScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = context.read<SectionNavigator>();
    // Each section paints into its own layer: scrolling moves the layers
    // instead of repainting the page, and a section that animates repaints
    // only itself.
    Widget anchor(SiteSection section, Widget child) => RepaintBoundary(
        child: KeyedSubtree(key: navigator.keyFor(section), child: child));

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              const SiteHeader(),
              // A Column rather than a lazy list, so every section is built
              // and the navigator can scroll to any of them.
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    anchor(SiteSection.top, const HeroSection()),
                    const RepaintBoundary(child: TechMarquee()),
                    anchor(SiteSection.build, const CapabilitiesSection()),
                    anchor(SiteSection.work, const ProjectsSection()),
                    anchor(SiteSection.playground, const PlaygroundSection()),
                    anchor(SiteSection.experience, const ExperienceSection()),
                    anchor(SiteSection.education, const EducationSection()),
                    anchor(SiteSection.contact, const ContactSection()),
                  ],
                ),
              ),
              const SliverToBoxAdapter(
                  child: RepaintBoundary(child: SiteFooter())),
            ],
          ),
          Positioned.fill(
            child: BlocSelector<HomeBloc, HomeState, bool>(
              selector: (state) => state.revealed,
              builder: (context, revealed) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: revealed
                    ? const SizedBox.shrink()
                    : const SizedBox.expand(child: WidgetTreeLoader()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
