import 'package:material_ui/material_ui.dart';

import '../../app/configuration/app_preferences.dart';
import '../../core/design_system/components/components.dart';
import '../../core/models/finance_models.dart';
import '../../core/services/finance_service.dart';

/// Financial analytics with timeframe selector, summary metrics, custom
/// interactive cashflow bar chart, and category ring breakdown.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    super.key,
    required this.finance,
    required this.preferences,
  });

  final FinanceService finance;
  final AppPreferences preferences;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _timeframe = 1; // 0 = Week, 1 = Month, 2 = Quarter

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoints;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[widget.finance, widget.preferences]),
      builder: (BuildContext context, _) {
        final bool masked = widget.preferences.maskBalances;
        final List<CashflowPoint> series =
            widget.finance.cashflowSeries(_timeframe);
        final double periodIncome =
            series.fold<double>(0, (double s, CashflowPoint p) => s + p.income);
        final double periodExpense =
            series.fold<double>(0, (double s, CashflowPoint p) => s + p.expense);
        final double netSaved = periodIncome - periodExpense;

        final Widget summaryStrip = AppSummaryCard(
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppMetricDisplay(
                  label: 'Income',
                  amount: periodIncome,
                  masked: masked,
                  includeDecimals: false,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppMetricDisplay(
                  label: 'Expenses',
                  amount: periodExpense,
                  masked: masked,
                  includeDecimals: false,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppMetricDisplay(
                  label: 'Net saved',
                  amount: netSaved,
                  masked: masked,
                  includeDecimals: false,
                ),
              ),
            ],
          ),
        );

        final Widget cashflowSection = AppSummaryCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const AppSectionHeading(title: 'Cashflow trend'),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Tap or drag across periods to inspect income vs spending.',
                style: context.typography.supportingText,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppCashflowChart(points: series, height: 210),
            ],
          ),
        );

        final Widget categorySection = AppSummaryCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const AppSectionHeading(title: 'Spending by category'),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Select a category row to highlight its share.',
                style: context.typography.supportingText,
              ),
              const SizedBox(height: AppSpacing.s20),
              AppCategoryChart(totals: widget.finance.spendingByCategory()),
            ],
          ),
        );

        return Column(
          children: <Widget>[
            const AppHeader(
              title: 'Analytics',
              subtitle: 'Cashflow and category distribution',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppSpacing.s8,
                  bottom: AppSpacing.s32,
                ),
                child: ResponsiveFrame(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppSegmentedControl<int>(
                        segments: const <int, String>{
                          0: 'Week',
                          1: '6 Months',
                          2: 'Quarterly',
                        },
                        selected: _timeframe,
                        onChanged: (int v) => setState(() => _timeframe = v),
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      summaryStrip,
                      const SizedBox(height: AppSpacing.s24),
                      if (bp.twoColumnLayout)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: cashflowSection),
                            const SizedBox(width: AppSpacing.s24),
                            Expanded(child: categorySection),
                          ],
                        )
                      else ...<Widget>[
                        cashflowSection,
                        const SizedBox(height: AppSpacing.s24),
                        categorySection,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
