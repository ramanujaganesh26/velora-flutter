import 'package:material_ui/material_ui.dart';

import '../tokens/app_motion.dart';

/// Smooth fade + subtle upward shift route transition respecting reduced motion.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
          transitionDuration: AppMotion.page,
          reverseTransitionDuration: AppMotion.component,
          pageBuilder: (BuildContext context, _, _) => builder(context),
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            if (AppMotion.reduceMotion(context)) {
              return child;
            }
            final CurvedAnimation curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.easeOut,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}
