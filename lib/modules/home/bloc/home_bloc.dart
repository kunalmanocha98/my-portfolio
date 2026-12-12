import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/state/content_cubit.dart';
import 'package:portfolio/core/state/content_state.dart';
import 'package:portfolio/modules/home/state/home_state.dart';

/// Drives the start-up loader from the real load state of every section.
/// The page is revealed once all sections and fonts are in, but not before
/// [minimumDisplay], so a fast load doesn't flash the loader.
class HomeBloc extends Cubit<HomeState> {
  HomeBloc(
    this._sections, {
    required Future<void> fonts,
    this.minimumDisplay = const Duration(milliseconds: 500),
  }) : super(HomeState(steps: {
          for (final name in _sections.keys) name: LoadStep.pending
        })) {
    _shownAt = DateTime.now();
    for (final MapEntry(key: name, value: cubit) in _sections.entries) {
      _apply(name, cubit.state);
      _subscriptions.add(cubit.stream.listen((s) => _apply(name, s)));
    }
    fonts.then((_) => _update(state.copyWith(fontsReady: true)),
        onError: (_) => _update(state.copyWith(fontsReady: true)));
  }

  final Map<String, ContentCubit<Object?>> _sections;
  final Duration minimumDisplay;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  late final DateTime _shownAt;
  Timer? _revealTimer;

  void retry(String section) => _sections[section]?.load();

  /// Shows the page even though some sections failed; they show their own
  /// retry inline.
  void skip() => _update(state.copyWith(revealed: true));

  void _apply(String name, ContentState<Object?> sectionState) {
    final step = switch (sectionState) {
      ContentLoading() => LoadStep.pending,
      ContentLoaded() => LoadStep.done,
      ContentFailed() => LoadStep.failed,
    };
    _update(state.copyWith(steps: {...state.steps, name: step}));
  }

  void _update(HomeState next) {
    if (isClosed) return;
    emit(next);
    if (next.allLoaded && !next.revealed && _revealTimer == null) {
      final wait = minimumDisplay - DateTime.now().difference(_shownAt);
      _revealTimer = Timer(wait.isNegative ? Duration.zero : wait,
          () => _update(state.copyWith(revealed: true)));
    }
  }

  @override
  Future<void> close() async {
    _revealTimer?.cancel();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
