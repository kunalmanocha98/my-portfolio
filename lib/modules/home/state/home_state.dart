import 'package:equatable/equatable.dart';

enum LoadStep { pending, done, failed }

class HomeState extends Equatable {
  const HomeState({
    required this.steps,
    this.fontsReady = false,
    this.revealed = false,
  });

  /// Load progress per section, in page order.
  final Map<String, LoadStep> steps;
  final bool fontsReady;

  /// True once the loader has gone and the page is showing.
  final bool revealed;

  bool get allLoaded =>
      fontsReady && steps.values.every((s) => s == LoadStep.done);
  bool get anyFailed => steps.values.contains(LoadStep.failed);
  int get doneCount => steps.values.where((s) => s == LoadStep.done).length;

  HomeState copyWith(
          {Map<String, LoadStep>? steps, bool? fontsReady, bool? revealed}) =>
      HomeState(
        steps: steps ?? this.steps,
        fontsReady: fontsReady ?? this.fontsReady,
        revealed: revealed ?? this.revealed,
      );

  @override
  List<Object> get props => [steps, fontsReady, revealed];
}
