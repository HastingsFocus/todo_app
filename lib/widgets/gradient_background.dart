import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final List<Color> colors;
  final Alignment begin;
  final Alignment end;

  /// Main constructor where you can pass custom colors and alignment.
  const GradientBackground({
    Key? key,
    required this.child,
    this.colors = const [AppColors.primary, AppColors.primaryDark],
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  }) : super(key: key);

  /// Convenient primary gradient using the app's primary colors.
  GradientBackground.primary({
    Key? key,
    required this.child,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  })  : colors = const [AppColors.primary, AppColors.primaryDark],
        super(key: key);

  /// A softer gradient using primaryLight and primary.
  GradientBackground.soft({
    Key? key,
    required this.child,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  })  : colors = const [AppColors.primaryLight, AppColors.primary],
        super(key: key);

  /// A subtle background suitable for cards/sections.
  GradientBackground.subtle({
    Key? key,
    required this.child,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
  })  : colors = const [AppColors.primaryLight, AppColors.background],
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: begin,
          end: end,
        ),
      ),
      child: child,
    );
  }
}
