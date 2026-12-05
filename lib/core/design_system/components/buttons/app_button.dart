import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum AppButtonVariant {
  primary,
  secondary,
  ghost,
  destructive,
}

enum AppButtonSize {
  compact,
  regular,
  large,
}

/// Velora tactile button supporting default, pressed, focused, disabled, and
/// loading states with minimum 48dp touch targets.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = false,
    this.enableHaptics = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final bool enableHaptics;
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _handleTap() {
    if (!_enabled) return;
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Duration duration = AppMotion.resolve(context, AppMotion.micro);

    final ({Color bg, Color pressedBg, Color fg, Color border}) palette =
        switch (widget.variant) {
      AppButtonVariant.primary => (
          bg: c.primary,
          pressedBg: c.primaryPressed,
          fg: c.onPrimary,
          border: Colors.transparent,
        ),
      AppButtonVariant.secondary => (
          bg: c.surface,
          pressedBg: c.background,
          fg: c.primaryText,
          border: c.border,
        ),
      AppButtonVariant.ghost => (
          bg: Colors.transparent,
          pressedBg: c.primarySubtle.withValues(alpha: 0.65),
          fg: c.primary,
          border: Colors.transparent,
        ),
      AppButtonVariant.destructive => (
          bg: c.errorSubtle,
          pressedBg: c.error.withValues(alpha: 0.2),
          fg: c.error,
          border: c.error.withValues(alpha: 0.35),
        ),
    };

    final double minHeight = switch (widget.size) {
      AppButtonSize.compact => AppSpacing.minTouchTarget,
      AppButtonSize.regular => 50,
      AppButtonSize.large => 56,
    };

    final EdgeInsets padding = switch (widget.size) {
      AppButtonSize.compact => const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
      AppButtonSize.regular => const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s12,
        ),
      AppButtonSize.large => const EdgeInsets.symmetric(
          horizontal: AppSpacing.s24,
          vertical: AppSpacing.s16,
        ),
    };

    final Color resolvedBg = !_enabled
        ? (widget.variant == AppButtonVariant.ghost
            ? Colors.transparent
            : c.divider.withValues(alpha: 0.7))
        : (_pressed
            ? palette.pressedBg
            : (_hovered
                ? Color.lerp(palette.bg, palette.pressedBg, 0.35) ?? palette.bg
                : palette.bg));

    final Color resolvedFg = _enabled ? palette.fg : c.mutedText;

    final Widget content = widget.isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(palette.fg),
            ),
          )
        : Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (widget.leadingIcon != null) ...<Widget>[
                ExcludeSemantics(
                  child: Icon(widget.leadingIcon, size: 18, color: resolvedFg),
                ),
                const SizedBox(width: AppSpacing.s8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: t.labelStrong.copyWith(color: resolvedFg),
                ),
              ),
              if (widget.trailingIcon != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                ExcludeSemantics(
                  child: Icon(widget.trailingIcon, size: 18, color: resolvedFg),
                ),
              ],
            ],
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        mouseCursor:
            _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTap: _enabled ? _handleTap : null,
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.easeOut,
            constraints: BoxConstraints(
              minHeight: minHeight,
              minWidth:
                  widget.expand ? double.infinity : AppSpacing.minTouchTarget,
            ),
            padding: padding,
            decoration: BoxDecoration(
              color: resolvedBg,
              borderRadius: AppRadius.buttonRadius,
              border: Border.all(
                color: _focused ? c.primary : palette.border,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Center(
              widthFactor: widget.expand ? null : 1.0,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
