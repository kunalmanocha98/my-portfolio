import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/state/content_cubit.dart';
import 'package:portfolio/core/state/content_state.dart';
import 'package:portfolio/core/strings.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/widgets/buttons.dart';

/// Builds a section from its cubit: the content once loaded, an inline retry
/// if loading failed, and nothing while loading (the start-up loader covers
/// that).
class ContentBuilder<C extends ContentCubit<T>, T> extends StatelessWidget {
  const ContentBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<C, ContentState<T>>(builder: (context, state) {
        return switch (state) {
          ContentLoaded(:final data) => builder(context, data),
          ContentFailed() => _Failed(onRetry: context.read<C>().load),
          ContentLoading() => const SizedBox(height: 240),
        };
      });
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = PortfolioColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        children: [
          Text(AppStrings.loadFailed, style: AppType.body(15, color: c.muted)),
          TextLink(
              label: AppStrings.retry, icon: Icons.refresh, onTap: onRetry),
        ],
      ),
    );
  }
}
