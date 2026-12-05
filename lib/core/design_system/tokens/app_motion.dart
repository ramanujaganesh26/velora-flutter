import 'package:material_ui/material_ui.dart';

/// Motion timing and curve system honoring OS reduced-motion preferences.
abstract final class AppMotion {
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration component = Duration(milliseconds: 220);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration chart = Duration(milliseconds: 480);
  static const Duration shimmer = Duration(milliseconds: 1300);

  static const Curve easeOut = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve easeInOut = Cubic(0.4, 0.0, 0.2, 1.0);

  static bool reduceMotion(BuildContext context) {
    final MediaQueryData? mq = MediaQuery.maybeOf(context);
    if (mq == null) return false;
    return mq.disableAnimations || mq.accessibleNavigation;
  }

  static Duration resolve(BuildContext context, Duration duration) {
    return reduceMotion(context) ? Duration.zero : duration;
  }
}
