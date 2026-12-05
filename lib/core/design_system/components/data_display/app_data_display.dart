import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../utilities/currency_formatter.dart';
import '../../animations/animated_number_text.dart';
import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

/// Clean editorial section heading with optional trailing action link/button.
class AppSectionHeading extends StatelessWidget {
  const AppSectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.sectionHeading,
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
              foregroundColor: c.primary,
            ),
            child: Text(
              actionLabel!,
              style: t.bodyMedium.copyWith(
                color: c.primary,
                fontWeight: FontWeight.w600,
                fontVariations: const <FontVariation>[
                  FontVariation.weight(600),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Concise numeric metric display with tabular Manrope typography.
class AppMetricDisplay extends StatelessWidget {
  const AppMetricDisplay({
    super.key,
    required this.label,
    required this.amount,
    this.masked = false,
    this.subtitle,
    this.trendLabel,
    this.trendTone = AppStatusTone.success,
    this.large = false,
    this.includeDecimals = true,
  });

  final String label;
  final double amount;
  final bool masked;
  final String? subtitle;
  final String? trendLabel;
  final AppStatusTone trendTone;
  final bool large;
  final bool includeDecimals;

  @override
  Widget build(BuildContext context) {
    final t = context.typography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: t.bodyMedium),
        const SizedBox(height: AppSpacing.s4),
        AnimatedNumberText(
          amount: amount,
          masked: masked,
          includeDecimals: includeDecimals,
          style: large ? t.figureLarge : t.figureMedium,
        ),
        if (trendLabel != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s8),
          AppStatusIndicator(label: trendLabel!, tone: trendTone),
        ] else if (subtitle != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(subtitle!, style: t.supportingText),
        ],
      ],
    );
  }
}

/// Restrained bordered summary surface container.
class AppSummaryCard extends StatelessWidget {
  const AppSummaryCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.featured = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool featured;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final e = context.elevation;
    final BorderRadius radius =
        featured ? AppRadius.featuredRadius : AppRadius.cardRadius;

    return Container(
      decoration: BoxDecoration(
        color: featured ? c.elevatedSurface : c.surface,
        borderRadius: radius,
        border: Border.all(color: c.border, width: 1),
        boxShadow: featured ? e.subtle : e.none,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Transaction / activity list item with category glyph, timestamp, status,
/// and tabular signed amount.
class AppActivityRow extends StatelessWidget {
  const AppActivityRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    this.statusLabel,
    this.masked = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final double amount;
  final IconData icon;
  final String? statusLabel;
  final bool masked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final bool isIncome = amount > 0;

    return Semantics(
      button: onTap != null,
      label: '$title, $subtitle, ${masked ? "hidden" : CurrencyFormatter.format(amount, showPlusSign: true)}',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.inputRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isIncome
                        ? c.successSubtle
                        : c.background,
                    borderRadius: AppRadius.inputRadius,
                    border: Border.all(
                      color: isIncome
                          ? c.success.withValues(alpha: 0.25)
                          : c.border,
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Icon(
                      icon,
                      size: 19,
                      color: isIncome ? c.success : c.primaryText,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.componentHeading.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.supportingText,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      masked
                          ? '₹••••'
                          : CurrencyFormatter.format(amount, showPlusSign: true),
                      style: t.figureRow.copyWith(
                        color: isIncome ? c.success : c.primaryText,
                      ),
                    ),
                    if (statusLabel != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(statusLabel!, style: t.supportingText),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum AppStatusTone {
  neutral,
  primary,
  success,
  warning,
  error,
  info,
}

/// Compact semantic status pill pairing icon/dot + label.
class AppStatusIndicator extends StatelessWidget {
  const AppStatusIndicator({
    super.key,
    required this.label,
    this.tone = AppStatusTone.neutral,
    this.icon,
  });

  final String label;
  final AppStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    final ({Color bg, Color fg}) colors = switch (tone) {
      AppStatusTone.neutral => (bg: c.background, fg: c.secondaryText),
      AppStatusTone.primary => (
          bg: c.primarySubtle,
          fg: c.brightness == Brightness.dark ? c.primary : c.primaryPressed,
        ),
      AppStatusTone.success => (bg: c.successSubtle, fg: c.success),
      AppStatusTone.warning => (bg: c.warningSubtle, fg: c.warning),
      AppStatusTone.error => (bg: c.errorSubtle, fg: c.error),
      AppStatusTone.info => (bg: c.informationSubtle, fg: c.information),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            ExcludeSemantics(child: Icon(icon, size: 13, color: colors.fg)),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.supportingText.copyWith(
                color: colors.fg,
                fontWeight: FontWeight.w600,
                fontVariations: const <FontVariation>[FontVariation.weight(600)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linear or circular progress indicator respecting reduced motion.
class AppProgressIndicator extends StatelessWidget {
  const AppProgressIndicator({
    super.key,
    required this.progress,
    this.circular = false,
    this.size = 56,
    this.strokeWidth = 6,
    this.color,
    this.center,
    this.semanticLabel,
  });

  final double progress;
  final bool circular;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget? center;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final double clamped = progress.clamp(0.0, 1.0);
    final Color activeColor = color ?? c.primary;
    final Color trackColor = c.divider;
    final Duration duration = AppMotion.resolve(context, AppMotion.component);

    if (!circular) {
      return Semantics(
        label: semanticLabel ?? '${(clamped * 100).round()}% progress',
        child: ClipRRect(
          borderRadius: AppRadius.pillRadius,
          child: SizedBox(
            height: strokeWidth,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: clamped),
              duration: duration,
              curve: AppMotion.easeOut,
              builder: (BuildContext context, double value, _) {
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ColoredBox(color: trackColor),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: activeColor,
                          borderRadius: AppRadius.pillRadius,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel ?? '${(clamped * 100).round()}% complete',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration: duration,
          curve: AppMotion.easeOut,
          builder: (BuildContext context, double value, Widget? child) {
            return CustomPaint(
              painter: _CircularProgressPainter(
                progress: value,
                strokeWidth: strokeWidth,
                activeColor: activeColor,
                trackColor: trackColor,
              ),
              child: child,
            );
          },
          child: center != null ? Center(child: center) : null,
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  const _CircularProgressPainter({
    required this.progress,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Editorial initials avatar for Profile and account headers.
class AppProfileAvatar extends StatelessWidget {
  const AppProfileAvatar({
    super.key,
    required this.initials,
    this.size = 56,
  });

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.primarySubtle,
        shape: BoxShape.circle,
        border: Border.all(color: c.primary.withValues(alpha: 0.25), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: t.sectionHeading.copyWith(
          fontSize: size * 0.36,
          color: c.brightness == Brightness.dark ? c.primary : c.primaryPressed,
        ),
      ),
    );
  }
}

/// Consistent grouped-list settings row supporting navigation or trailing widget.
class AppSettingsRow extends StatelessWidget {
  const AppSettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Color fg = destructive ? c.error : c.primaryText;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  icon,
                  size: 20,
                  color: destructive ? c.error : c.secondaryText,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: t.bodyLarge.copyWith(
                        fontSize: 15,
                        color: fg,
                        fontWeight: FontWeight.w500,
                        fontVariations: const <FontVariation>[
                          FontVariation.weight(500),
                        ],
                      ),
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: t.supportingText),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: c.mutedText,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
