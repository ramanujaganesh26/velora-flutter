import 'package:material_ui/material_ui.dart';

enum AppScreenClass {
  compact, // < 600dp (phones)
  medium, // 600–839dp (large phones, landscape phones, small tablets)
  expanded, // >= 840dp (tablets / wide windows)
}

@immutable
class AppBreakpoints {
  const AppBreakpoints({
    required this.screenClass,
    required this.horizontalPadding,
    required this.useNavigationRail,
    required this.twoColumnLayout,
    required this.maxContentWidth,
  });

  final AppScreenClass screenClass;
  final double horizontalPadding;
  final bool useNavigationRail;
  final bool twoColumnLayout;
  final double maxContentWidth;

  static const double compactMax = 599;
  static const double mediumMax = 839;

  factory AppBreakpoints.of(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return AppBreakpoints.fromWidth(size.width);
  }

  factory AppBreakpoints.fromWidth(double width) {
    if (width <= compactMax) {
      return const AppBreakpoints(
        screenClass: AppScreenClass.compact,
        horizontalPadding: 20,
        useNavigationRail: false,
        twoColumnLayout: false,
        maxContentWidth: 640,
      );
    }
    if (width <= mediumMax) {
      return const AppBreakpoints(
        screenClass: AppScreenClass.medium,
        horizontalPadding: 24,
        useNavigationRail: true,
        twoColumnLayout: false,
        maxContentWidth: 760,
      );
    }
    return const AppBreakpoints(
      screenClass: AppScreenClass.expanded,
      horizontalPadding: 32,
      useNavigationRail: true,
      twoColumnLayout: true,
      maxContentWidth: 1120,
    );
  }
}
