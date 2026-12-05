import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'buttons/app_icon_button.dart';

/// Pinned SafeArea application header preventing scrolled content from ever
/// colliding with the Android status bar.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.showBack = false,
    this.onBack,
    this.actions = const <Widget>[],
    this.showBottomDivider = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool showBottomDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final bp = context.breakpoints;

    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: showBottomDivider
            ? Border(bottom: BorderSide(color: c.divider, width: 1))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bp.maxContentWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                bp.horizontalPadding,
                AppSpacing.s12,
                bp.horizontalPadding,
                AppSpacing.s12,
              ),
              child: Row(
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    leading!,
                    const SizedBox(width: AppSpacing.s12),
                  ] else if (showBack) ...<Widget>[
                    AppIconButton(
                      icon: Icons.arrow_back_rounded,
                      semanticLabel: 'Back',
                      onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.screenTitle,
                        ),
                        if (subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.supportingText,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (actions.isNotEmpty) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    ...actions,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
