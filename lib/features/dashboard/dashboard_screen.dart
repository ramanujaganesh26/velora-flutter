import 'package:material_ui/material_ui.dart';

import '../../app/configuration/app_preferences.dart';
import '../../core/design_system/components/components.dart';
import '../../core/models/finance_models.dart';
import '../../core/services/finance_service.dart';
import '../../core/utilities/currency_formatter.dart';

/// Primary Overview dashboard featuring one focal net-worth vessel, quick
/// working actions, weekly cashflow pulse, budget pace, and recent activity.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.finance,
    required this.preferences,
    required this.onNavigateTab,
    required this.onOpenSettings,
  });

  final FinanceService finance;
  final AppPreferences preferences;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bp = context.breakpoints;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[finance, preferences]),
      builder: (BuildContext context, _) {
        final bool masked = preferences.maskBalances;

        final Widget balanceHero = StaggeredEntrance(
          index: 0,
          child: _NetWorthHeroVessel(
            finance: finance,
            masked: masked,
            onToggleMask: preferences.toggleMaskBalances,
          ),
        );

        final Widget quickActions = StaggeredEntrance(
          index: 1,
          child: _QuickActionsRow(
            onSend: () => _openQuickTransferSheet(context),
            onAddExpense: () => _openRecordExpenseSheet(context),
            onCards: () => onNavigateTab(3),
            onAnalytics: () => onNavigateTab(2),
          ),
        );

        final Widget cashflowCard = StaggeredEntrance(
          index: 2,
          child: AppSummaryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppSectionHeading(
                  title: 'Weekly cashflow',
                  actionLabel: 'Details',
                  onAction: () => onNavigateTab(2),
                ),
                const SizedBox(height: AppSpacing.s12),
                AppCashflowChart(
                  points: finance.cashflowSeries(0),
                  height: 164,
                ),
              ],
            ),
          ),
        );

        final Widget budgetPace = StaggeredEntrance(
          index: 3,
          child: AppSummaryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppSectionHeading(
                  title: 'Monthly budget pace',
                  actionLabel: 'Wallet',
                  onAction: () => onNavigateTab(3),
                ),
                const SizedBox(height: AppSpacing.s12),
                ...finance.budgets.take(3).map((BudgetAllocationModel b) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                    child: _BudgetPaceRow(budget: b, masked: masked),
                  );
                }),
              ],
            ),
          ),
        );

        final Widget recentActivity = StaggeredEntrance(
          index: 4,
          child: AppSummaryCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                  child: AppSectionHeading(
                    title: 'Recent activity',
                    actionLabel: 'View all',
                    onAction: () => onNavigateTab(1),
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                ...List<Widget>.generate(
                  finance.transactions.take(4).length,
                  (int i) {
                    final TransactionModel tx = finance.transactions[i];
                    return Column(
                      children: <Widget>[
                        AppActivityRow(
                          title: tx.merchant,
                          subtitle:
                              '${tx.category.label} • ${_formatDayLabel(tx.timestamp)}',
                          amount: tx.amount,
                          icon: tx.category.icon,
                          statusLabel: tx.status == TransactionStatus.pending
                              ? 'Pending'
                              : null,
                          masked: masked,
                          onTap: () => _showTxDetail(context, tx),
                        ),
                        if (i < 3) Divider(color: c.divider),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );

        return Column(
          children: <Widget>[
            AppHeader(
              title: 'Overview',
              subtitle: 'Welcome back, ${finance.profile.fullName.split(' ').first}',
              actions: <Widget>[
                AppIconButton(
                  icon: masked
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  semanticLabel:
                      masked ? 'Show balances' : 'Hide balances',
                  onPressed: preferences.toggleMaskBalances,
                ),
                AppIconButton(
                  icon: Icons.settings_outlined,
                  semanticLabel: 'Open settings',
                  onPressed: onOpenSettings,
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                color: c.primary,
                onRefresh: finance.refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                    top: AppSpacing.s8,
                    bottom: AppSpacing.s32,
                  ),
                  child: ResponsiveFrame(
                    child: bp.twoColumnLayout
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                flex: 5,
                                child: Column(
                                  children: <Widget>[
                                    balanceHero,
                                    const SizedBox(height: AppSpacing.s20),
                                    quickActions,
                                    const SizedBox(height: AppSpacing.s24),
                                    budgetPace,
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s24),
                              Expanded(
                                flex: 6,
                                child: Column(
                                  children: <Widget>[
                                    cashflowCard,
                                    const SizedBox(height: AppSpacing.s24),
                                    recentActivity,
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              balanceHero,
                              const SizedBox(height: AppSpacing.s20),
                              quickActions,
                              const SizedBox(height: AppSpacing.s24),
                              cashflowCard,
                              const SizedBox(height: AppSpacing.s24),
                              budgetPace,
                              const SizedBox(height: AppSpacing.s24),
                              recentActivity,
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDayLabel(DateTime dt) {
    final DateTime now = DateTime(2026, 12, 5);
    final DateTime date = DateTime(dt.year, dt.month, dt.day);
    final int diff = now.difference(date).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${dt.month}/${dt.day}';
  }

  void _openQuickTransferSheet(BuildContext context) {
    final TextEditingController recipientCtrl = TextEditingController();
    final TextEditingController amountCtrl = TextEditingController(text: '120');
    String? error;

    showAppBottomSheet<void>(
      context: context,
      title: 'Send transfer',
      subtitle: 'Local simulation — updates checking balance & activity.',
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppTextInput(
                  label: 'Recipient',
                  controller: recipientCtrl,
                  hintText: 'e.g., Jordan Lee',
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppTextInput(
                  label: 'Amount (INR)',
                  controller: amountCtrl,
                  hintText: '0.00',
                  errorText: error,
                  prefixIcon: Icons.currency_rupee_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: AppSpacing.s24),
                AppButton(
                  label: 'Send transfer',
                  expand: true,
                  onPressed: () {
                    final String recipient = recipientCtrl.text.trim();
                    final double? amount = double.tryParse(amountCtrl.text.trim());
                    if (recipient.isEmpty || amount == null || amount <= 0) {
                      setSheetState(() {
                        error = 'Enter a recipient name and positive amount.';
                      });
                      return;
                    }
                    finance.recordTransaction(
                      merchant: 'Transfer • $recipient',
                      amount: -amount,
                      category: TransactionCategory.transfer,
                      note: 'Instant local transfer',
                    );
                    Navigator.of(sheetContext).pop();
                    showAppToast(
                      context,
                      message:
                          'Sent ${CurrencyFormatter.format(amount)} to $recipient',
                      type: AppToastType.success,
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openRecordExpenseSheet(BuildContext context) {
    final TextEditingController merchantCtrl = TextEditingController();
    final TextEditingController amountCtrl = TextEditingController();
    TransactionCategory category = TransactionCategory.dining;
    String? error;

    showAppBottomSheet<void>(
      context: context,
      title: 'Log expense',
      subtitle: 'Add a fictional expense to test budgets and analytics.',
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextInput(
                  label: 'Merchant',
                  controller: merchantCtrl,
                  hintText: 'e.g., Blue Bottle Coffee',
                  prefixIcon: Icons.storefront_outlined,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppTextInput(
                  label: 'Amount (INR)',
                  controller: amountCtrl,
                  hintText: '24.50',
                  errorText: error,
                  prefixIcon: Icons.currency_rupee_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text('Category', style: ctx.typography.labelStrong),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  children: <TransactionCategory>[
                    TransactionCategory.dining,
                    TransactionCategory.groceries,
                    TransactionCategory.transit,
                    TransactionCategory.software,
                  ].map((TransactionCategory cat) {
                    return AppFilterChip(
                      label: cat.label,
                      selected: category == cat,
                      onTap: () => setSheetState(() => category = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.s24),
                AppButton(
                  label: 'Add expense',
                  expand: true,
                  onPressed: () {
                    final String m = merchantCtrl.text.trim();
                    final double? val = double.tryParse(amountCtrl.text.trim());
                    if (m.isEmpty || val == null || val <= 0) {
                      setSheetState(() {
                        error = 'Enter a merchant and valid amount.';
                      });
                      return;
                    }
                    finance.recordTransaction(
                      merchant: m,
                      amount: -val,
                      category: category,
                    );
                    Navigator.of(sheetContext).pop();
                    showAppToast(
                      context,
                      message: 'Logged ${CurrencyFormatter.format(val)} at $m',
                      type: AppToastType.success,
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showTxDetail(BuildContext context, TransactionModel tx) {
    final t = context.typography;
    final c = context.colors;

    showAppBottomSheet<void>(
      context: context,
      title: tx.merchant,
      subtitle: '${tx.category.label} • ${tx.accountName}',
      builder: (BuildContext sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  CurrencyFormatter.format(tx.amount, showPlusSign: true),
                  style: t.figureLarge.copyWith(
                    color: tx.isIncome ? c.success : c.primaryText,
                  ),
                ),
                AppStatusIndicator(
                  label: tx.status.label,
                  tone: tx.status == TransactionStatus.settled
                      ? AppStatusTone.success
                      : AppStatusTone.warning,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            if (tx.referenceCode != null)
              Text('Reference: ${tx.referenceCode}', style: t.bodyMedium),
            if (tx.note != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s8),
              Text('Note: ${tx.note}', style: t.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.s20),
            AppButton(
              label: 'Done',
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        );
      },
    );
  }
}

class _NetWorthHeroVessel extends StatelessWidget {
  const _NetWorthHeroVessel({
    required this.finance,
    required this.masked,
    required this.onToggleMask,
  });

  final FinanceService finance;
  final bool masked;
  final VoidCallback onToggleMask;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Container(
      padding: AppSpacing.featuredCardPadding,
      decoration: BoxDecoration(
        color: c.cardVesselBackground,
        borderRadius: AppRadius.featuredRadius,
        border: Border.all(
          color: c.brightness == Brightness.dark
              ? c.border
              : const Color(0xFF283344),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Total net worth',
                  style: t.bodyMedium.copyWith(color: c.cardVesselSecondary),
                ),
              ),
              InkWell(
                onTap: onToggleMask,
                borderRadius: AppRadius.pillRadius,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: AppRadius.pillRadius,
                  ),
                  child: Text(
                    masked ? 'Show' : 'Hide',
                    style: t.supportingText.copyWith(
                      color: c.cardVesselForeground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          AnimatedNumberText(
            amount: finance.totalNetWorth,
            masked: masked,
            style: t.figureHero.copyWith(color: c.cardVesselForeground),
          ),
          const SizedBox(height: AppSpacing.s12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s4,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF6DD5A2).withValues(alpha: 0.16),
              borderRadius: AppRadius.pillRadius,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const ExcludeSemantics(
                  child: Icon(
                    Icons.north_east_rounded,
                    size: 14,
                    color: Color(0xFF6DD5A2),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '+6.4% vs last month',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.supportingText.copyWith(
                      color: const Color(0xFF6DD5A2),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Divider(color: Colors.white.withValues(alpha: 0.10)),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Checking',
                      style: t.supportingText.copyWith(
                        color: c.cardVesselSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedNumberText(
                      amount: finance.checkingBalance,
                      masked: masked,
                      style: t.figureMedium.copyWith(
                        color: c.cardVesselForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Treasury Vault',
                      style: t.supportingText.copyWith(
                        color: c.cardVesselSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedNumberText(
                      amount: finance.vaultBalance,
                      masked: masked,
                      style: t.figureMedium.copyWith(
                        color: c.cardVesselForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onSend,
    required this.onAddExpense,
    required this.onCards,
    required this.onAnalytics,
  });

  final VoidCallback onSend;
  final VoidCallback onAddExpense;
  final VoidCallback onCards;
  final VoidCallback onAnalytics;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _QuickActionTile(
            icon: Icons.arrow_upward_rounded,
            label: 'Send',
            onTap: onSend,
            primary: true,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.add_rounded,
            label: 'Expense',
            onTap: onAddExpense,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.credit_card_outlined,
            label: 'Cards',
            onTap: onCards,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.bar_chart_rounded,
            label: 'Insights',
            onTap: onAnalytics,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: primary ? c.primarySubtle : c.surface,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(
                color: primary ? c.primary.withValues(alpha: 0.35) : c.border,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: 20,
                    color: primary
                        ? (c.brightness == Brightness.dark
                            ? c.primary
                            : c.primaryPressed)
                        : c.primaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.supportingText.copyWith(
                    color: c.primaryText,
                    fontWeight: FontWeight.w600,
                    fontVariations: const <FontVariation>[
                      FontVariation.weight(600),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BudgetPaceRow extends StatelessWidget {
  const _BudgetPaceRow({
    required this.budget,
    required this.masked,
  });

  final BudgetAllocationModel budget;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final Color barColor = budget.isNearLimit ? c.warning : c.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                budget.category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodyMedium.copyWith(
                  color: c.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Flexible(
              child: Text(
                masked
                    ? '₹•••• / ₹••••'
                    : '${CurrencyFormatter.format(budget.spent, includeDecimals: false)} / ${CurrencyFormatter.format(budget.limit, includeDecimals: false)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.supportingText.copyWith(color: c.secondaryText),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        AppProgressIndicator(
          progress: budget.progress,
          strokeWidth: 7,
          color: barColor,
          semanticLabel:
              '${budget.category.label} budget ${(budget.progress * 100).round()}% used',
        ),
      ],
    );
  }
}
