import 'package:material_ui/material_ui.dart';

import '../icons/velora_brand_mark.dart';
import '../theme/app_theme.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

@immutable
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Anchored, refined mobile bottom navigation bar with outline icons, clear
/// selected pill indicator, and readable destination labels.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Duration duration = AppMotion.resolve(context, AppMotion.micro);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.divider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            children: List<Widget>.generate(items.length, (int index) {
              final AppNavItem item = items[index];
              final bool selected = index == selectedIndex;
              final Color fgColor = selected ? c.primary : c.secondaryText;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onSelected(index),
                    borderRadius: AppRadius.buttonRadius,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          AnimatedContainer(
                            duration: duration,
                            curve: AppMotion.easeOut,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? c.primarySubtle
                                  : Colors.transparent,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: ExcludeSemantics(
                              child: Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 21,
                                color: fgColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.navLabel.copyWith(
                              color: fgColor,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              fontVariations: <FontVariation>[
                                FontVariation.weight(selected ? 600 : 500),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Adaptive vertical navigation rail for tablet & landscape layouts.
class AppNavRail extends StatelessWidget {
  const AppNavRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.footer,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Duration duration = AppMotion.resolve(context, AppMotion.micro);

    return Container(
      width: 232,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.divider, width: 1)),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s8,
                ),
                child: VeloraWordmark(iconSize: 28, fontSize: 19),
              ),
              const SizedBox(height: AppSpacing.s24),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.s4),
                  itemBuilder: (BuildContext context, int index) {
                    final AppNavItem item = items[index];
                    final bool selected = index == selectedIndex;
                    final Color fgColor = selected ? c.primary : c.secondaryText;

                    return Semantics(
                      button: true,
                      selected: selected,
                      label: item.label,
                      child: InkWell(
                        onTap: () => onSelected(index),
                        borderRadius: AppRadius.buttonRadius,
                        child: AnimatedContainer(
                          duration: duration,
                          curve: AppMotion.easeOut,
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s12,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? c.primarySubtle
                                : Colors.transparent,
                            borderRadius: AppRadius.buttonRadius,
                          ),
                          child: Row(
                            children: <Widget>[
                              ExcludeSemantics(
                                child: Icon(
                                  selected ? item.selectedIcon : item.icon,
                                  size: 20,
                                  color: fgColor,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyMedium.copyWith(
                                    color: selected
                                        ? c.primaryText
                                        : c.secondaryText,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    fontVariations: <FontVariation>[
                                      FontVariation.weight(
                                        selected ? 600 : 500,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}
