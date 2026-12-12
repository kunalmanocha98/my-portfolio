import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object> get props => [];
}

class ThemeChangedEvent extends ThemeEvent {
  const ThemeChangedEvent(this.themeMode);

  final ThemeMode themeMode;

  @override
  List<Object> get props => [themeMode];
}

class ThemeToggleEvent extends ThemeEvent {
  const ThemeToggleEvent();
}

class SeedChangedEvent extends ThemeEvent {
  const SeedChangedEvent(this.seed);

  final Seed seed;

  @override
  List<Object> get props => [seed];
}
