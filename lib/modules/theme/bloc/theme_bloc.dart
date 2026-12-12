import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/modules/theme/event/theme_event.dart';
import 'package:portfolio/modules/theme/state/theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(const ThemeState()) {
    on<ThemeChangedEvent>(
        (event, emit) => emit(state.copyWith(themeMode: event.themeMode)));
    on<ThemeToggleEvent>((event, emit) => emit(state.copyWith(
        themeMode: state.isDark ? ThemeMode.light : ThemeMode.dark)));
    on<SeedChangedEvent>(
        (event, emit) => emit(state.copyWith(seed: event.seed)));
  }
}
