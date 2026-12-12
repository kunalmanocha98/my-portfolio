import 'package:equatable/equatable.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum PlaygroundTab { animation, layout, theme }

/// The curves on offer, with what each one does.
enum PlaygroundCurve {
  easeInOut(Curves.easeInOut,
      'Cubic(0.42, 0, 0.58, 1). Starts slowly, speeds up, then settles.'),
  fastOutSlowIn(Curves.fastOutSlowIn,
      'Cubic(0.4, 0, 0.2, 1). Material motion: a quick start and a long, gentle landing.'),
  easeOutBack(Curves.easeOutBack,
      'Cubic(0.175, 0.885, 0.32, 1.275). Overshoots the target slightly, then comes back.'),
  bounceOut(Curves.bounceOut,
      'Hits the target and bounces three times, like a dropped ball.'),
  elasticOut(Curves.elasticOut,
      'ElasticOutCurve(0.4). Overshoots by about 27% and wobbles back, like a spring.');

  const PlaygroundCurve(this.curve, this.note);

  final Curve curve;
  final String note;
}

class PlaygroundState extends Equatable {
  const PlaygroundState({
    this.tab = PlaygroundTab.animation,
    this.curve = PlaygroundCurve.elasticOut,
    this.durationMs = 900,
    this.atEnd = false,
    this.direction = Axis.horizontal,
    this.main = MainAxisAlignment.spaceBetween,
    this.cross = CrossAxisAlignment.center,
  });

  final PlaygroundTab tab;
  final PlaygroundCurve curve;
  final int durationMs;

  /// Whether the ball sits at the right; Run flips it.
  final bool atEnd;

  /// Row or Column.
  final Axis direction;
  final MainAxisAlignment main;
  final CrossAxisAlignment cross;

  PlaygroundState copyWith({
    PlaygroundTab? tab,
    PlaygroundCurve? curve,
    int? durationMs,
    bool? atEnd,
    Axis? direction,
    MainAxisAlignment? main,
    CrossAxisAlignment? cross,
  }) =>
      PlaygroundState(
        tab: tab ?? this.tab,
        curve: curve ?? this.curve,
        durationMs: durationMs ?? this.durationMs,
        atEnd: atEnd ?? this.atEnd,
        direction: direction ?? this.direction,
        main: main ?? this.main,
        cross: cross ?? this.cross,
      );

  @override
  List<Object?> get props =>
      [tab, curve, durationMs, atEnd, direction, main, cross];
}

/// The playground's controls. Seed and theme mode live in ThemeBloc, since
/// they re-theme the whole site.
class PlaygroundCubit extends Cubit<PlaygroundState> {
  PlaygroundCubit() : super(const PlaygroundState());

  void showTab(PlaygroundTab tab) => emit(state.copyWith(tab: tab));
  void pickCurve(PlaygroundCurve curve) => emit(state.copyWith(curve: curve));
  void setDuration(int ms) => emit(state.copyWith(durationMs: ms));
  void run() => emit(state.copyWith(atEnd: !state.atEnd));
  void setDirection(Axis direction) =>
      emit(state.copyWith(direction: direction));
  void setMain(MainAxisAlignment main) => emit(state.copyWith(main: main));
  void setCross(CrossAxisAlignment cross) => emit(state.copyWith(cross: cross));
}
