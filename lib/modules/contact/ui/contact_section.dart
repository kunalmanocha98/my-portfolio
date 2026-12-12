import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/layout/breakpoints.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/state/content_state.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';
import 'package:portfolio/core/widgets/content_builder.dart';
import 'package:portfolio/core/widgets/page_section.dart';
import 'package:portfolio/core/widgets/surface_card.dart';
import 'package:portfolio/modules/contact/bloc/contact_bloc.dart';
import 'package:portfolio/modules/contact/model/contact_model.dart';
import 'package:portfolio/modules/personal/bloc/personal_bloc.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';

/// Email, CV, socials, and a form that opens the visitor's mail app. Nothing
/// is sent or stored by the site.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) => PageSection(
        inspectLabel: 'AutofillGroup → TextField',
        top: context.fluid(32, 4, 48),
        child: ContentBuilder<ContactBloc, ContactResponse>(
          builder: (context, contact) => SurfaceCard(
            radius: 32,
            padding: EdgeInsets.all(context.fluid(24, 5, 64)),
            child: LayoutBuilder(builder: (context, constraints) {
              final gap = context.fluid(28, 4, 56);
              final details = _Details(contact: contact);
              final form = _MessageForm(email: contact.email);
              if (constraints.maxWidth < 360 + gap + 340) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [details, SizedBox(height: gap), form],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: details),
                  SizedBox(width: gap),
                  Expanded(child: form),
                ],
              );
            }),
          ),
        ),
      );
}

class _Details extends StatefulWidget {
  const _Details({required this.contact});

  final ContactResponse contact;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  /// Null until a copy is tried, then whether it worked, for 1.8 s.
  bool? _copied;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    final ok = await context.read<LinkService>().copy(widget.contact.email);
    if (!mounted) return;
    setState(() => _copied = ok);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1800),
        () => mounted ? setState(() => _copied = null) : null);
  }

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    final links = context.read<LinkService>();
    final personal = context.watch<PersonalBloc>().state;
    final cv = personal is ContentLoaded<PersonalDetailsResponse>
        ? personal.data.cv
        : null;
    final email = widget.contact.email;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow(AppStrings.contactEyebrow),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(AppStrings.getInTouch,
              style: AppType.display(context.fluid(40, 6.4, 88),
                  em: -0.04, height: 0.98)),
        ),
        const SizedBox(height: 24),
        TextLink(
          label: email,
          icon: null,
          onTap: () => links.email(email),
          style: AppType.display(context.fluid(20, 2.6, 32),
              weight: FontWeight.w500),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            PillButton(
              label: switch (_copied) {
                true => AppStrings.copied,
                false => AppStrings.copyFailed,
                null => AppStrings.copyEmail,
              },
              icon: switch (_copied) {
                true => Icons.check,
                false => Icons.error_outline,
                null => Icons.content_copy,
              },
              onPressed: _copy,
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
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(top: 20),
          decoration:
              BoxDecoration(border: Border(top: BorderSide(color: c.line))),
          child: Wrap(
            spacing: 24,
            runSpacing: 4,
            children: [
              for (final s in widget.contact.socialLinks)
                TextLink(
                  label: s.name,
                  style: AppType.body(16, weight: FontWeight.w500),
                  onTap: () => links.open(s.socialLinkUrl),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageForm extends StatefulWidget {
  const _MessageForm({required this.email});

  final String email;

  @override
  State<_MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends State<_MessageForm> {
  final _name = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _message.dispose();
    super.dispose();
  }

  void _openMailApp() {
    final name = _name.text.trim();
    context.read<LinkService>().email(
          widget.email,
          subject: 'Hello from ${name.isEmpty ? 'your portfolio' : name}',
          body: _message.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    InputDecoration decoration() => InputDecoration(
          filled: true,
          fillColor: c.surface,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.accentText),
          ),
        );
    final label = AppType.body(14, weight: FontWeight.w500);
    final input = AppType.body(16, height: 1.5, color: c.text);

    return Container(
      padding: EdgeInsets.all(context.fluid(20, 3, 28)),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.writeMessage,
                style: AppType.display(22, em: -0.01)),
            const SizedBox(height: 16),
            ExcludeSemantics(child: Text(AppStrings.yourName, style: label)),
            const SizedBox(height: 12),
            Semantics(
              label: AppStrings.yourName,
              child: TextField(
                controller: _name,
                style: input,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                decoration: decoration(),
              ),
            ),
            const SizedBox(height: 12),
            ExcludeSemantics(
                child: Text(AppStrings.whatBuilding, style: label)),
            const SizedBox(height: 12),
            Semantics(
              label: AppStrings.whatBuilding,
              child: TextField(
                controller: _message,
                style: input,
                minLines: 4,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: decoration(),
              ),
            ),
            const SizedBox(height: 16),
            PillButton(
              label: AppStrings.openEmailApp,
              icon: Icons.arrow_forward,
              variant: PillVariant.inverse,
              expand: true,
              onPressed: _openMailApp,
            ),
            const SizedBox(height: 12),
            Text(AppStrings.nothingSent,
                style: AppType.body(13, height: 1.5, color: c.muted)),
          ],
        ),
      ),
    );
  }
}
