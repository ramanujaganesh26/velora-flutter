import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

/// Filter chip with >=48dp touch height and crisp border/selected fill.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Duration duration = AppMotion.resolve(context, AppMotion.micro);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1.0,
            heightFactor: 1.0,
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.easeOut,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s8,
              ),
              decoration: BoxDecoration(
                color: selected ? c.primarySubtle : c.surface,
                borderRadius: AppRadius.pillRadius,
                border: Border.all(
                  color: selected ? c.primary : c.border,
                  width: 1,
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodyMedium.copyWith(
                  color: selected
                      ? (c.brightness == Brightness.dark
                          ? c.primary
                          : c.primaryPressed)
                      : c.secondaryText,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  fontVariations: <FontVariation>[
                    FontVariation.weight(selected ? 600 : 500),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean segmented control for switching views, timeframes, or appearance modes.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Duration duration = AppMotion.resolve(context, AppMotion.micro);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.brightness == Brightness.dark
            ? c.surface
            : c.divider.withValues(alpha: 0.7),
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        children: segments.entries.map((MapEntry<T, String> entry) {
          final bool isSelected = entry.key == selected;
          return Expanded(
            child: Semantics(
              button: true,
              selected: isSelected,
              label: entry.value,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(entry.key),
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.easeOut,
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
                  decoration: BoxDecoration(
                    color: isSelected ? c.elevatedSurface : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? Border.all(color: c.border, width: 1)
                        : null,
                  ),
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium.copyWith(
                      color: isSelected ? c.primaryText : c.secondaryText,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontVariations: <FontVariation>[
                        FontVariation.weight(isSelected ? 600 : 500),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
