import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_breakpoints.dart';

/// Constrains page content width cleanly on tablets while applying consistent
/// horizontal gutters (20–32dp) and SafeArea awareness.
class ResponsiveFrame extends StatelessWidget {
  const ResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth,
    this.applyPadding = true,
  });

  final Widget child;
  final double? maxWidth;
  final bool applyPadding;

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoints;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth ?? bp.maxContentWidth),
        child: Padding(
          padding: applyPadding
              ? EdgeInsets.symmetric(horizontal: bp.horizontalPadding)
              : EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}

/// Switches layouts cleanly across compact phone, medium, and expanded tablet.
class ResponsiveLayoutBuilder extends StatelessWidget {
  const ResponsiveLayoutBuilder({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) {
    final AppScreenClass screenClass = context.breakpoints.screenClass;
    return switch (screenClass) {
      AppScreenClass.compact => compact(context),
      AppScreenClass.medium => (medium ?? compact)(context),
      AppScreenClass.expanded => (expanded ?? medium ?? compact)(context),
    };
  }
}
