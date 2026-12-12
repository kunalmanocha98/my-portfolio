import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/inspect/inspect_frame.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/navigation/section_navigator.dart';
import 'package:portfolio/core/state/content_state.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/modules/personal/bloc/device_preview_cubit.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';
import 'package:portfolio/modules/projects/bloc/project_bloc.dart';
import 'package:portfolio/modules/projects/bloc/project_selection_cubit.dart';
import 'package:portfolio/modules/projects/models/project_model.dart';

const _photo = AssetImage('assets/images/profile.jpg');

/// The phone in the hero: one widget tree drawn with Android or iOS chrome.
class DevicePreview extends StatelessWidget {
  const DevicePreview({super.key, required this.personal});

  final PersonalDetailsResponse personal;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final state = context.watch<DevicePreviewCubit>().state;
    final cubit = context.read<DevicePreviewCubit>();
    return InspectFrame(
      label: 'switch (platform) → Material 3 | Cupertino chrome',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: 'Platform',
            container: true,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: ShapeDecoration(
                color: c.surface,
                shape: StadiumBorder(side: BorderSide(color: c.line)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (platform, label) in const [
                    (DevicePlatform.android, 'Android'),
                    (DevicePlatform.ios, 'iOS'),
                  ]) ...[
                    if (platform == DevicePlatform.ios)
                      const SizedBox(width: 4),
                    ChoicePill(
                      label: label,
                      selected: state.platform == platform,
                      bordered: false,
                      height: 40,
                      onTap: () => cubit.showPlatform(platform),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Scales down as a picture would on screens narrower than the phone.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: _Phone(state: state, personal: personal),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(AppStrings.demoCaption,
                textAlign: TextAlign.center,
                style: AppType.mono(12, height: 1.5, color: c.muted)),
          ),
        ],
      ),
    );
  }
}

/// Colours and type of the phone's own UI, per platform and brightness.
class _PhoneStyle {
  _PhoneStyle(this.android, bool dark, this.site)
      : bg = android
            ? (dark ? const Color(0xFF131517) : const Color(0xFFFAFAF6))
            : (dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7)),
        surface = android
            ? (dark ? const Color(0xFF1F2225) : const Color(0xFFECEDE6))
            : (dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF)),
        bar = android
            ? (dark ? const Color(0xFF1A1D20) : const Color(0xFFEFF0E9))
            : (dark ? const Color(0xF0161618) : const Color(0xF0F9F9F9)),
        text = android
            ? (dark ? const Color(0xFFE8E6E0) : const Color(0xFF1A1C19))
            : (dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000)),
        muted = android
            ? (dark ? const Color(0xFFA9ADB3) : const Color(0xFF565B54))
            : (dark ? const Color(0xFF98989F) : const Color(0xFF6C6C70)),
        line = android
            ? (dark ? const Color(0xFF2E3236) : const Color(0xFFD6D8CF))
            : (dark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8));

  final bool android;
  final PortfolioColors site;
  final Color bg, surface, bar, text, muted, line;

  /// Roboto on Android. iOS uses Inter: the web can't load SF Pro.
  TextStyle type(double size,
      {FontWeight weight = FontWeight.w400, Color? color, double em = 0}) {
    final style = android
        ? AppType.roboto(size, weight: weight, color: color ?? text)
        : AppType.body(size, weight: weight, color: color ?? text);
    return style.copyWith(letterSpacing: em * size, height: 1.3);
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.state, required this.personal});

  final DevicePreviewState state;
  final PersonalDetailsResponse personal;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final ph = _PhoneStyle(
        state.isAndroid, Theme.of(context).brightness == Brightness.dark, c);
    final content = switch (state.tab) {
      DeviceTab.home => _HomeTab(ph: ph, personal: personal),
      DeviceTab.projects => _ProjectsTab(ph: ph),
      DeviceTab.chat => _ChatTab(ph: ph, state: state, script: personal.chat),
      DeviceTab.profile => _ProfileTab(ph: ph, personal: personal),
    };

    return Container(
      width: 300,
      height: 620,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF050506),
        borderRadius: BorderRadius.circular(48),
        boxShadow: [
          BoxShadow(color: c.line, spreadRadius: 1),
          const BoxShadow(
              color: Color(0x8C000000),
              offset: Offset(0, 40),
              blurRadius: 80,
              spreadRadius: -40),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          color: ph.bg,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AppBar(ph: ph, tab: state.tab, name: personal.name),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                      // Chat scrolls its own messages.
                      child: state.tab == DeviceTab.chat
                          ? content
                          : _FillOrScroll(child: content),
                    ),
                  ),
                  _NavBar(ph: ph, current: state.tab),
                ],
              ),
              // Punch-hole camera or Dynamic Island.
              Positioned(
                top: ph.android ? 12 : 10,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: ph.android ? 10 : 84,
                    height: ph.android ? 10 : 24,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar({required this.ph, required this.tab, required this.name});

  final _PhoneStyle ph;
  final DeviceTab tab;
  final String name;

  @override
  Widget build(BuildContext context) {
    final title = switch (tab) {
      DeviceTab.home => name,
      DeviceTab.projects => 'Projects',
      DeviceTab.chat => 'Chat',
      DeviceTab.profile => 'Profile',
    };
    return Padding(
      padding: ph.android
          ? const EdgeInsets.fromLTRB(16, 38, 16, 10)
          : const EdgeInsets.fromLTRB(16, 46, 16, 8),
      child: Row(
        crossAxisAlignment:
            ph.android ? CrossAxisAlignment.center : CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title,
                  style: ph.android
                      ? ph.type(20, weight: FontWeight.w500)
                      : ph.type(26, weight: FontWeight.w700, em: -0.02)),
            ),
          ),
          Semantics(
            button: true,
            label: 'View profile',
            child: GestureDetector(
              onTap: () =>
                  context.read<DevicePreviewCubit>().showTab(DeviceTab.profile),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: CircleAvatar(
                    radius: ph.android ? 16 : 15, backgroundImage: _photo),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.ph, required this.personal});

  final _PhoneStyle ph;
  final PersonalDetailsResponse personal;

  @override
  Widget build(BuildContext context) {
    final p = personal;
    final role = p.currentRole;
    if (!ph.android) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Card(
            ph: ph,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: _NameRow(ph: ph, personal: p, photo: 46, nameSize: 17),
          ),
          const SizedBox(height: 10),
          _GroupLabel(ph: ph, label: 'About'),
          const SizedBox(height: 10),
          _InfoList(ph: ph, rows: [
            if (p.deviceStats.isNotEmpty)
              (
                'Experience',
                '${p.deviceStats.first.value} ${p.deviceStats.first.label}'
              ),
            ('Now', role.company),
            ('Platforms', p.platforms),
          ]),
          const SizedBox(height: 10),
          _GetInTouch(ph: ph),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          ph: ph,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _NameRow(ph: ph, personal: p, photo: 44, nameSize: 15),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (i, s) in p.deviceStats.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                            color: ph.bg,
                            borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.value,
                                style: ph.type(16, weight: FontWeight.w500)),
                            Text(s.label, style: ph.type(11, color: ph.muted)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
          child: Text('Now',
              style: ph.type(12, weight: FontWeight.w500, color: ph.muted)),
        ),
        const SizedBox(height: 10),
        _Card(
          ph: ph,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: ph.bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.work_outline, size: 18, color: ph.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(role.company,
                        style: ph.type(14, weight: FontWeight.w500)),
                    Text('${role.title} · since ${role.since}',
                        style: ph.type(12, color: ph.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _GetInTouch(ph: ph),
      ],
    );
  }
}

class _ProjectsTab extends StatelessWidget {
  const _ProjectsTab({required this.ph});

  final _PhoneStyle ph;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProjectBloc>().state;
    if (state is! ContentLoaded<ProjectsResponse>) {
      return const SizedBox.shrink();
    }
    final projects = state.data.projects;
    final selected = context.watch<ProjectSelectionCubit>().state;
    final c = ph.site;

    void open(int i) {
      context.read<ProjectSelectionCubit>().select(i);
      context
          .read<SectionNavigator>()
          .scrollTo(SiteSection.work, animate: !context.reduceMotion);
    }

    Widget avatar(int i, ProjectItem p) {
      final on = i == selected;
      return Container(
        width: ph.android ? 40 : 34,
        height: ph.android ? 40 : 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? c.accent : ph.bg,
          borderRadius: BorderRadius.circular(ph.android ? 20 : 9),
        ),
        child: Text(p.mono,
            style: ph.type(ph.android ? 13 : 12,
                weight: ph.android ? FontWeight.w500 : FontWeight.w600,
                color: on ? c.onAccent : ph.text)),
      );
    }

    Widget row(int i, ProjectItem p) => Semantics(
          button: true,
          label: 'Open the ${p.shortName} case study',
          excludeSemantics: true,
          child: InkWell(
            onTap: () => open(i),
            borderRadius: BorderRadius.circular(ph.android ? 18 : 0),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: 14, vertical: ph.android ? 12 : 10),
              child: Row(
                children: [
                  avatar(i, p),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.shortName,
                            style: ph.type(ph.android ? 14 : 15,
                                weight: ph.android
                                    ? FontWeight.w500
                                    : FontWeight.w400)),
                        Text(p.short, style: ph.type(12, color: ph.muted)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right,
                      size: ph.android ? 18 : 16,
                      color: ph.android ? ph.text : ph.muted),
                ],
              ),
            ),
          ),
        );

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ph.android)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('Tap a project to open its case study',
                  style: ph.type(12, color: ph.muted)),
            )
          else
            _GroupLabel(ph: ph, label: 'Tap to open the case study'),
          const SizedBox(height: 10),
          if (ph.android)
            for (final (i, p) in projects.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              _Card(ph: ph, padding: EdgeInsets.zero, child: row(i, p)),
            ]
          else
            _Card(
              ph: ph,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, p) in projects.indexed) ...[
                    if (i > 0)
                      Divider(height: 0.5, thickness: 0.5, color: ph.line),
                    row(i, p),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatTab extends StatelessWidget {
  const _ChatTab({required this.ph, required this.state, required this.script});

  final _PhoneStyle ph;
  final DevicePreviewState state;
  final ChatScript script;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DevicePreviewCubit>();
    final c = ph.site;
    final messages = <ChatMessage>[
      (fromKunal: true, text: script.intro),
      ...state.messages,
    ];
    final left =
        script.replies.where((q) => !state.asked.contains(q.id)).toList();

    Widget bubble(ChatMessage m, {bool latest = false}) {
      const r = Radius.circular(18);
      const tail = Radius.circular(6);
      final radius = !ph.android
          ? const BorderRadius.all(r)
          : m.fromKunal
              ? const BorderRadius.only(
                  topLeft: r, topRight: r, bottomRight: r, bottomLeft: tail)
              : const BorderRadius.only(
                  topLeft: r, topRight: r, bottomLeft: r, bottomRight: tail);
      // At most 84% wide, hugging its own side.
      return FractionallySizedBox(
        widthFactor: 0.84,
        alignment: m.fromKunal ? Alignment.centerLeft : Alignment.centerRight,
        child: Align(
          alignment: m.fromKunal ? Alignment.centerLeft : Alignment.centerRight,
          child: Semantics(
            liveRegion: latest,
            label: m.fromKunal ? 'Kunal' : 'You',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: m.fromKunal ? ph.surface : c.accent,
                borderRadius: radius,
              ),
              child: Text(m.text,
                  style: ph
                      .type(14, color: m.fromKunal ? ph.text : c.onAccent)
                      .copyWith(height: 1.4)),
            ),
          ),
        ),
      );
    }

    // Newest at the bottom: the list is reversed so it starts there.
    final items = <Widget>[
      if (state.typing) _TypingBubble(ph: ph),
      for (final (i, m) in messages.reversed.indexed)
        bubble(m, latest: i == 0 && !state.typing),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView.separated(
            reverse: true,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => items[i],
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          label: 'Questions',
          container: true,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final q in left)
                _ReplyChip(ph: ph, label: q.label, onTap: () => cubit.ask(q)),
              if (left.isEmpty)
                _ReplyChip(ph: ph, label: 'Start over', onTap: cubit.startOver),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReplyChip extends StatelessWidget {
  const _ReplyChip(
      {required this.ph, required this.label, required this.onTap});

  final _PhoneStyle ph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(ph.android ? 8 : 999),
      side: BorderSide(color: ph.line),
    );
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Container(
            constraints: const BoxConstraints(minHeight: 34),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: ShapeDecoration(shape: shape),
            child: Text(label, style: ph.type(12, weight: FontWeight.w500)),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble({required this.ph});

  final _PhoneStyle ph;

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dots = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.reduceMotion ? _dots.value = 1 : _dots.repeat();
  }

  @override
  void dispose() {
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ph = widget.ph;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: 'Kunal is typing',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
              color: ph.surface, borderRadius: BorderRadius.circular(18)),
          child: AnimatedBuilder(
            animation: _dots,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Opacity(
                    // Each dot brightens in turn.
                    opacity: 0.3 +
                        0.7 * (1 - ((_dots.value * 3 - i) % 3).clamp(0, 1)),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                          color: ph.muted, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.ph, required this.personal});

  final _PhoneStyle ph;
  final PersonalDetailsResponse personal;

  @override
  Widget build(BuildContext context) {
    final p = personal;
    final role = p.currentRole;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Center(
          child: Semantics(
            image: true,
            label: 'Photo of ${p.name}',
            child: const CircleAvatar(radius: 52, backgroundImage: _photo),
          ),
        ),
        const SizedBox(height: 12),
        Text(p.name,
            textAlign: TextAlign.center,
            style: ph.type(20,
                weight: ph.android ? FontWeight.w500 : FontWeight.w600)),
        Text(p.title,
            textAlign: TextAlign.center, style: ph.type(13, color: ph.muted)),
        const SizedBox(height: 16),
        _InfoList(ph: ph, rows: [
          ('Role', role.title),
          ('Company', role.company),
          ('Since', role.since),
          ('Platforms', p.platforms),
        ]),
        const Spacer(),
        _GetInTouch(ph: ph),
      ],
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.ph, required this.current});

  final _PhoneStyle ph;
  final DeviceTab current;

  static const _tabs = [
    (DeviceTab.home, 'Home', Icons.home_outlined),
    (DeviceTab.projects, 'Projects', Icons.work_outline),
    (DeviceTab.chat, 'Chat', Icons.chat_bubble_outline),
    (DeviceTab.profile, 'Profile', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final c = ph.site;
    final cubit = context.read<DevicePreviewCubit>();
    return Container(
      padding: ph.android
          ? const EdgeInsets.only(top: 10, bottom: 16)
          : const EdgeInsets.only(top: 6, bottom: 24),
      decoration: BoxDecoration(
        color: ph.bar,
        border: ph.android
            ? null
            : Border(top: BorderSide(color: ph.line, width: 0.5)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              for (final (tab, label, icon) in _tabs)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: tab == current,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => cubit.showTab(tab),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: ph.android ? 48 : 44),
                          child: ph.android
                              ? Column(
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      width: 56,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: tab == current
                                            ? c.accent
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Icon(icon,
                                          size: 20,
                                          color: tab == current
                                              ? c.onAccent
                                              : ph.text),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(label,
                                        style: ph.type(12,
                                            weight: FontWeight.w500)),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Icon(icon,
                                        size: 24,
                                        color: tab == current
                                            ? c.accentText
                                            : ph.muted),
                                    const SizedBox(height: 2),
                                    Text(label,
                                        style: ph.type(10,
                                            weight: FontWeight.w500,
                                            color: tab == current
                                                ? c.accentText
                                                : ph.muted)),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (!ph.android)
            Positioned(
              bottom: -16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 110,
                  height: 4,
                  decoration: BoxDecoration(
                      color: ph.text, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fills the screen when the tab fits, so its last button sits at the
/// bottom, and scrolls when it doesn't (long values, large text).
class _FillOrScroll extends StatelessWidget {
  const _FillOrScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(child: child),
          ),
        ),
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.ph, required this.padding, required this.child});

  final _PhoneStyle ph;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ph.surface,
          borderRadius: BorderRadius.circular(ph.android ? 18 : 12),
        ),
        child: child,
      );
}

class _NameRow extends StatelessWidget {
  const _NameRow({
    required this.ph,
    required this.personal,
    required this.photo,
    required this.nameSize,
  });

  final _PhoneStyle ph;
  final PersonalDetailsResponse personal;
  final double photo;
  final double nameSize;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          CircleAvatar(radius: photo / 2, backgroundImage: _photo),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(personal.name,
                    style: ph.type(nameSize,
                        weight:
                            ph.android ? FontWeight.w500 : FontWeight.w600)),
                Text(personal.title,
                    style: ph.type(ph.android ? 12 : 13, color: ph.muted)),
              ],
            ),
          ),
        ],
      );
}

/// iOS grouped-list caption.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.ph, required this.label});

  final _PhoneStyle ph;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
        child: Text(label.toUpperCase(),
            style: ph.type(12, color: ph.muted, em: 0.02)),
      );
}

class _InfoList extends StatelessWidget {
  const _InfoList({required this.ph, required this.rows});

  final _PhoneStyle ph;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => _Card(
        ph: ph,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, (label, value)) in rows.indexed) ...[
              if (i > 0) Divider(height: 0.5, thickness: 0.5, color: ph.line),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  children: [
                    Text(label, style: ph.type(ph.android ? 14 : 15)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(value,
                          textAlign: TextAlign.end,
                          style:
                              ph.type(ph.android ? 14 : 15, color: ph.muted)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
}

class _GetInTouch extends StatelessWidget {
  const _GetInTouch({required this.ph});

  final _PhoneStyle ph;

  @override
  Widget build(BuildContext context) {
    final c = ph.site;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: AppStrings.getInTouch,
      child: Material(
        color: ph.android ? c.accent : ph.surface,
        borderRadius: BorderRadius.circular(ph.android ? 22 : 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(ph.android ? 22 : 12),
          onTap: () => context
              .read<SectionNavigator>()
              .scrollTo(SiteSection.contact, animate: !context.reduceMotion),
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(AppStrings.getInTouch,
                  style: ph.android
                      ? ph.type(14, weight: FontWeight.w500, color: c.onAccent)
                      : ph.type(15,
                          weight: FontWeight.w600, color: c.accentText)),
            ),
          ),
        ),
      ),
    );
  }
}
