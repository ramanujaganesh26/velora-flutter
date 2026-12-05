import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../models/finance_models.dart';
import '../../../utilities/currency_formatter.dart';
import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

@immutable
class CategorySlice {
  const CategorySlice({
    required this.category,
    required this.amount,
    required this.share,
    required this.color,
  });

  final TransactionCategory category;
  final double amount;
  final double share;
  final Color color;
}

/// Custom-painted segmented category ring paired with an interactive legend list.
class AppCategoryChart extends StatefulWidget {
  const AppCategoryChart({
    super.key,
    required this.totals,
  });

  final Map<TransactionCategory, double> totals;

  @override
  State<AppCategoryChart> createState() => _AppCategoryChartState();
}

class _AppCategoryChartState extends State<AppCategoryChart> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    final List<MapEntry<TransactionCategory, double>> sorted =
        widget.totals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    final double grandTotal = sorted.fold<double>(
      0,
      (double sum, MapEntry<TransactionCategory, double> e) => sum + e.value,
    );

    if (sorted.isEmpty || grandTotal <= 0) {
      return Text('No expense categories yet.', style: t.bodyMedium);
    }

    final List<CategorySlice> slices = List<CategorySlice>.generate(
      sorted.length,
      (int i) => CategorySlice(
        category: sorted[i].key,
        amount: sorted[i].value,
        share: sorted[i].value / grandTotal,
        color: c.chartSeries[i % c.chartSeries.length],
      ),
    );

    final int safeIndex = _selectedIndex.clamp(0, slices.length - 1);
    final CategorySlice active = slices[safeIndex];
    final Duration duration = AppMotion.resolve(context, AppMotion.chart);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 520;
        final Widget ring = RepaintBoundary(
          child: SizedBox(
            width: 156,
            height: 156,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: duration,
              curve: AppMotion.easeOut,
              builder: (BuildContext context, double progress, Widget? child) {
                return CustomPaint(
                  painter: _CategoryRingPainter(
                    slices: slices,
                    selectedIndex: safeIndex,
                    progress: progress,
                    trackColor: c.divider,
                  ),
                  child: child,
                );
              },
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        active.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.supportingText,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${(active.share * 100).round()}%',
                        style: t.figureMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        final Widget legend = Column(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(slices.length, (int index) {
            final CategorySlice s = slices[index];
            final bool selected = index == safeIndex;
            return InkWell(
              onTap: () => setState(() => _selectedIndex = index),
              borderRadius: AppRadius.inputRadius,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s8,
                ),
                decoration: BoxDecoration(
                  color: selected ? c.background : Colors.transparent,
                  borderRadius: AppRadius.inputRadius,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Text(
                        s.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium.copyWith(
                          color: selected ? c.primaryText : c.secondaryText,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(
                        s.amount,
                        includeDecimals: false,
                      ),
                      style: t.figureRow.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }),
        );

        if (wide) {
          return Row(
            children: <Widget>[
              ring,
              const SizedBox(width: AppSpacing.s24),
              Expanded(child: legend),
            ],
          );
        }

        return Column(
          children: <Widget>[
            ring,
            const SizedBox(height: AppSpacing.s16),
            legend,
          ],
        );
      },
    );
  }
}

class _CategoryRingPainter extends CustomPainter {
  const _CategoryRingPainter({
    required this.slices,
    required this.selectedIndex,
    required this.progress,
    required this.trackColor,
  });

  final List<CategorySlice> slices;
  final int selectedIndex;
  final double progress;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    const double baseStroke = 16;
    final double radius = (math.min(size.width, size.height) - baseStroke - 6) / 2;
    if (radius <= 0) return;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = baseStroke,
    );

    double startAngle = -math.pi / 2;
    const double gapAngle = 0.045;
    final double totalSweep = 2 * math.pi * progress;
    double consumed = 0;

    for (int i = 0; i < slices.length; i++) {
      final double fullSliceSweep = slices[i].share * 2 * math.pi;
      final double remaining = math.max(0.0, totalSweep - consumed);
      final double drawSweep = math.min(fullSliceSweep, remaining);
      consumed += fullSliceSweep;

      if (drawSweep <= gapAngle) {
        startAngle += fullSliceSweep;
        continue;
      }

      final bool isSelected = i == selectedIndex;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + gapAngle / 2,
        drawSweep - gapAngle,
        false,
        Paint()
          ..color = slices[i].color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? baseStroke + 4 : baseStroke
          ..strokeCap = StrokeCap.round,
      );
      startAngle += fullSliceSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryRingPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.progress != progress;
  }
}
