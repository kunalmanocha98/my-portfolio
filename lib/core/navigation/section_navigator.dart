import 'package:flutter/widgets.dart';

enum SiteSection {
  top,
  build,
  work,
  playground,
  experience,
  education,
  contact
}

/// Owns one key per page section so any widget can scroll the page to it.
class SectionNavigator {
  final Map<SiteSection, GlobalKey> _keys = {
    for (final s in SiteSection.values) s: GlobalKey(debugLabel: s.name),
  };

  GlobalKey keyFor(SiteSection section) => _keys[section]!;

  Future<void> scrollTo(SiteSection section, {bool animate = true}) async {
    final context = _keys[section]!.currentContext;
    if (context == null) return;
    await Scrollable.ensureVisible(
      context,
      duration: animate ? const Duration(milliseconds: 600) : Duration.zero,
      curve: Curves.easeInOutCubic,
    );
  }
}
