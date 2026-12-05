import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../buttons/app_button.dart';

/// Loading skeleton block respecting OS reduced-motion preferences.
class AppLoadingSkeleton extends StatefulWidget {
  const AppLoadingSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = AppRadius.cardRadius,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<AppLoadingSkeleton> createState() => _AppLoadingSkeletonState();
}

class _AppLoadingSkeletonState extends State<AppLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotion(context)) {
      _controller?.dispose();
      _controller = null;
    } else {
      _controller ??= AnimationController(
        vsync: this,
        duration: AppMotion.shimmer,
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Color base = c.divider;
    final Color highlight = c.surface;

    if (_controller == null) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: widget.borderRadius,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (BuildContext context, _) {
        final double slide = (_controller!.value * 2.4) - 1.2;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(slide - 0.7, -0.2),
              end: Alignment(slide + 0.7, 0.2),
              colors: <Color>[base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

/// Actionable empty state container.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: AppRadius.inputRadius,
              border: Border.all(color: c.border),
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: 22, color: c.secondaryText),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(title, textAlign: TextAlign.center, style: t.componentHeading),
          const SizedBox(height: AppSpacing.s4),
          Text(message, textAlign: TextAlign.center, style: t.bodyMedium),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              label: actionLabel!,
              size: AppButtonSize.compact,
              variant: AppButtonVariant.secondary,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Recoverable error state container.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s24),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: c.error.withValues(alpha: 0.4), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: c.errorSubtle,
                borderRadius: AppRadius.inputRadius,
              ),
              child: ExcludeSemantics(
                child: Icon(Icons.error_outline_rounded, size: 22, color: c.error),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Text(title, textAlign: TextAlign.center, style: t.componentHeading),
            const SizedBox(height: AppSpacing.s4),
            Text(message, textAlign: TextAlign.center, style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              label: retryLabel,
              size: AppButtonSize.compact,
              variant: AppButtonVariant.destructive,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline notification banner for contextual alerts or status notices.
class AppNotificationBanner extends StatelessWidget {
  const AppNotificationBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.isWarning = false,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final bool isWarning;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Color bg = isWarning ? c.warningSubtle : c.informationSubtle;
    final Color fg = isWarning ? c.warning : c.information;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.inputRadius,
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(child: Icon(icon, size: 18, color: fg)),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              message,
              style: t.supportingText.copyWith(
                color: c.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: t.supportingText.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum AppToastType { info, success, error }

void showAppToast(
  BuildContext context, {
  required String message,
  AppToastType type = AppToastType.info,
}) {
  final c = context.colors;
  final t = context.typography;
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final ({Color bg, Color fg, IconData icon}) palette = switch (type) {
    AppToastType.info => (
        bg: c.cardVesselBackground,
        fg: c.cardVesselForeground,
        icon: Icons.info_outline_rounded,
      ),
    AppToastType.success => (
        bg: c.successSubtle,
        fg: c.success,
        icon: Icons.check_circle_outline_rounded,
      ),
    AppToastType.error => (
        bg: c.errorSubtle,
        fg: c.error,
        icon: Icons.error_outline_rounded,
      ),
  };

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: palette.bg,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.inputRadius,
          side: BorderSide(color: palette.fg.withValues(alpha: 0.28)),
        ),
        content: Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(palette.icon, size: 18, color: palette.fg),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                message,
                style: t.bodyMedium.copyWith(
                  color: palette.fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
}) {
  final c = context.colors;
  final t = context.typography;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.surface,
    barrierColor: c.scrim,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: AppSpacing.sheetPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: AppRadius.pillRadius,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(title, style: t.sectionHeading),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s4),
                  Text(subtitle, style: t.bodyMedium),
                ],
                const SizedBox(height: AppSpacing.s20),
                builder(sheetContext),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<bool> showAppConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final t = context.typography;
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title, style: t.sectionHeading),
        content: Text(message, style: t.bodyMedium),
        actions: <Widget>[
          AppButton(
            label: 'Cancel',
            size: AppButtonSize.compact,
            variant: AppButtonVariant.ghost,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: confirmLabel,
            size: AppButtonSize.compact,
            variant: destructive
                ? AppButtonVariant.destructive
                : AppButtonVariant.primary,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
