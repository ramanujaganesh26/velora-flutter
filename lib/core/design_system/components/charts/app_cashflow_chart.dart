import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../models/finance_models.dart';
import '../../../utilities/currency_formatter.dart';
import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

/// Custom-painted interactive cashflow bar chart with axis labels, legend,
/// animated entrance, and touch/tap tooltip inspection.
class AppCashflowChart extends StatefulWidget {
  const AppCashflowChart({
    super.key,
    required this.points,
    this.height = 200,
    this.showLegend = true,
  });

  final List<CashflowPoint> points;
  final double height;
  final bool showLegend;

  @override
  State<AppCashflowChart> createState() => _AppCashflowChartState();
}

class _AppCashflowChartState extends State<AppCashflowChart> {
  int? _selectedIndex;

  void _handleTouch(Offset localPosition, double width) {
    if (widget.points.isEmpty || width <= 0) return;
    final double slotWidth = width / widget.points.length;
    final int idx =
        (localPosition.dx / slotWidth).floor().clamp(0, widget.points.length - 1);
    if (idx != _selectedIndex) {
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Duration duration = AppMotion.resolve(context, AppMotion.chart);
    final int effectiveIndex = (_selectedIndex != null &&
            _selectedIndex! < widget.points.length)
        ? _selectedIndex!
        : (widget.points.isNotEmpty ? widget.points.length - 1 : 0);

    final CashflowPoint? activePoint =
        widget.points.isNotEmpty ? widget.points[effectiveIndex] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (activePoint != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: AppRadius.inputRadius,
              border: Border.all(color: c.border, width: 1),
            ),
            child: Row(
              children: <Widget>[
                Text(
                  activePoint.label,
                  style: t.labelStrong,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.s12,
                    runSpacing: AppSpacing.s4,
                    children: <Widget>[
                      Text(
                        'In ${CurrencyFormatter.compact(activePoint.income)}',
                        style: t.supportingText.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w600,
                          fontVariations: const <FontVariation>[
                            FontVariation.weight(600),
                          ],
                        ),
                      ),
                      Text(
                        'Out ${CurrencyFormatter.compact(activePoint.expense)}',
                        style: t.supportingText.copyWith(
                          color: c.secondaryText,
                          fontWeight: FontWeight.w600,
                          fontVariations: const <FontVariation>[
                            FontVariation.weight(600),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  flex: 0,
                  child: Text(
                    CurrencyFormatter.format(
                      activePoint.net,
                      showPlusSign: true,
                      includeDecimals: false,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.figureRow.copyWith(
                      fontSize: 13,
                      color: activePoint.net >= 0 ? c.success : c.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.s16),
        RepaintBoundary(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double chartWidth = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (TapDownDetails d) =>
                    _handleTouch(d.localPosition, chartWidth),
                onHorizontalDragUpdate: (DragUpdateDetails d) =>
                    _handleTouch(d.localPosition, chartWidth),
                child: SizedBox(
                  height: widget.height,
                  width: double.infinity,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: duration,
                    curve: AppMotion.easeOut,
                    builder: (BuildContext context, double progress, _) {
                      return CustomPaint(
                        painter: _CashflowBarPainter(
                          points: widget.points,
                          selectedIndex: effectiveIndex,
                          progress: progress,
                          incomeColor: c.chartPositive,
                          expenseColor: c.chartNegative,
                          gridColor: c.divider,
                          labelColor: c.secondaryText,
                          activeLabelColor: c.primaryText,
                          highlightBg: c.primarySubtle.withValues(alpha: 0.45),
                          labelStyle: t.supportingText,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.showLegend) ...<Widget>[
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: <Widget>[
              _LegendItem(color: c.chartPositive, label: 'Income'),
              const SizedBox(width: AppSpacing.s16),
              _LegendItem(color: c.chartNegative, label: 'Expenses'),
            ],
          ),
        ],
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.typography;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(label, style: t.supportingText),
      ],
    );
  }
}

class _CashflowBarPainter extends CustomPainter {
  const _CashflowBarPainter({
    required this.points,
    required this.selectedIndex,
    required this.progress,
    required this.incomeColor,
    required this.expenseColor,
    required this.gridColor,
    required this.labelColor,
    required this.activeLabelColor,
    required this.highlightBg,
    required this.labelStyle,
  });

  final List<CashflowPoint> points;
  final int selectedIndex;
  final double progress;
  final Color incomeColor;
  final Color expenseColor;
  final Color gridColor;
  final Color labelColor;
  final Color activeLabelColor;
  final Color highlightBg;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double topPad = 8;
    const double bottomAxisHeight = 26;
    final double plotHeight = math.max(1.0, size.height - topPad - bottomAxisHeight);

    double maxVal = 1.0;
    for (final CashflowPoint p in points) {
      maxVal = math.max(maxVal, math.max(p.income, p.expense));
    }

    // Horizontal reference grid lines (3 levels)
    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 2; i++) {
      final double y = topPad + (plotHeight * i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double slotWidth = size.width / points.length;
    final double barWidth = math.min(14.0, slotWidth * 0.24);
    const double barGap = 4.0;

    for (int i = 0; i < points.length; i++) {
      final CashflowPoint p = points[i];
      final double centerX = (i + 0.5) * slotWidth;
      final bool isSelected = i == selectedIndex;

      if (isSelected) {
        final RRect highlight = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * slotWidth + 2,
            0,
            slotWidth - 4,
            topPad + plotHeight,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(highlight, Paint()..color = highlightBg);
      }

      final double incomeH = (p.income / maxVal) * plotHeight * progress;
      final double expenseH = (p.expense / maxVal) * plotHeight * progress;

      if (incomeH > 0) {
        final RRect inRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            centerX - barWidth - barGap / 2,
            topPad + plotHeight - incomeH,
            barWidth,
            incomeH,
          ),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(
          inRect,
          Paint()
            ..color = isSelected
                ? incomeColor
                : incomeColor.withValues(alpha: 0.78),
        );
      }

      if (expenseH > 0) {
        final RRect outRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            centerX + barGap / 2,
            topPad + plotHeight - expenseH,
            barWidth,
            expenseH,
          ),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(
          outRect,
          Paint()
            ..color = isSelected
                ? expenseColor
                : expenseColor.withValues(alpha: 0.65),
        );
      }

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: p.label,
          style: labelStyle.copyWith(
            color: isSelected ? activeLabelColor : labelColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(centerX - tp.width / 2, topPad + plotHeight + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CashflowBarPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.incomeColor != incomeColor ||
        oldDelegate.expenseColor != expenseColor;
  }
}
