import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';

class ThemeState extends Equatable {
  const ThemeState({this.themeMode = ThemeMode.dark, this.seed = Seed.lime});

  final ThemeMode themeMode;
  final Seed seed;

  bool get isDark => themeMode == ThemeMode.dark;

  ThemeState copyWith({ThemeMode? themeMode, Seed? seed}) => ThemeState(
      themeMode: themeMode ?? this.themeMode, seed: seed ?? this.seed);

  @override
  List<Object> get props => [themeMode, seed];
}
