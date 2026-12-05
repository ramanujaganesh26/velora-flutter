import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum AppIconButtonVariant {
  surface,
  subtle,
  primary,
}

/// Accessible icon control enforcing >=48x48dp hit target and tooltip.
class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = AppIconButtonVariant.surface,
    this.visualSize = 40.0,
    this.iconSize = 20.0,
    this.showIndicatorDot = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final double visualSize;
  final double iconSize;
  final bool showIndicatorDot;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Duration duration = AppMotion.resolve(context, AppMotion.micro);

    final ({Color bg, Color fg, Color border}) palette = switch (widget.variant) {
      AppIconButtonVariant.surface => (
          bg: c.surface,
          fg: c.primaryText,
          border: c.border,
        ),
      AppIconButtonVariant.subtle => (
          bg: c.primarySubtle,
          fg: c.isDark ? c.primary : c.primaryPressed,
          border: Colors.transparent,
        ),
      AppIconButtonVariant.primary => (
          bg: c.primary,
          fg: c.onPrimary,
          border: Colors.transparent,
        ),
    };

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: Tooltip(
        message: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: _enabled,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          mouseCursor:
              _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
            onTap: widget.onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.easeOut,
                  width: widget.visualSize,
                  height: widget.visualSize,
                  decoration: BoxDecoration(
                    color: _pressed
                        ? Color.lerp(palette.bg, c.border, 0.35)
                        : palette.bg,
                    borderRadius: AppRadius.buttonRadius,
                    border: Border.all(
                      color: _focused ? c.primary : palette.border,
                      width: _focused ? 2 : 1,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Icon(
                          widget.icon,
                          size: widget.iconSize,
                          color: _enabled ? palette.fg : c.mutedText,
                        ),
                      ),
                      if (widget.showIndicatorDot)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: c.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: palette.bg, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on AppColors {
  bool get isDark => brightness == Brightness.dark;
}
