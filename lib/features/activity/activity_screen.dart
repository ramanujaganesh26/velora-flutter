import 'package:material_ui/material_ui.dart';

import '../../app/configuration/app_preferences.dart';
import '../../core/design_system/components/components.dart';
import '../../core/models/finance_models.dart';
import '../../core/services/finance_service.dart';
import '../../core/utilities/currency_formatter.dart';

enum _ActivityFilter { all, income, expenses, pending }

/// Date-grouped transactions ledger with search, filtering, and receipt sheets.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.finance,
    required this.preferences,
  });

  final FinanceService finance;
  final AppPreferences preferences;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final TextEditingController _searchController = TextEditingController();
  _ActivityFilter _filter = _ActivityFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionModel> _applyFilters(List<TransactionModel> source) {
    final String q = _query.trim().toLowerCase();
    return source.where((TransactionModel tx) {
      final bool matchesFilter = switch (_filter) {
        _ActivityFilter.all => true,
        _ActivityFilter.income => tx.amount > 0,
        _ActivityFilter.expenses => tx.amount < 0,
        _ActivityFilter.pending => tx.status == TransactionStatus.pending,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return tx.merchant.toLowerCase().contains(q) ||
          tx.category.label.toLowerCase().contains(q) ||
          (tx.note?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Map<String, List<TransactionModel>> _groupByDate(List<TransactionModel> list) {
    final DateTime anchor = DateTime(2026, 12, 5);
    final Map<String, List<TransactionModel>> groups =
        <String, List<TransactionModel>>{};

    for (final TransactionModel tx in list) {
      final DateTime day =
          DateTime(tx.timestamp.year, tx.timestamp.month, tx.timestamp.day);
      final int diff = anchor.difference(day).inDays;
      final String label = diff <= 0
          ? 'Today'
          : (diff == 1 ? 'Yesterday' : 'Earlier this week');
      groups.putIfAbsent(label, () => <TransactionModel>[]).add(tx);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[widget.finance, widget.preferences]),
      builder: (BuildContext context, _) {
        final bool masked = widget.preferences.maskBalances;
        final List<TransactionModel> filtered =
            _applyFilters(widget.finance.transactions);
        final Map<String, List<TransactionModel>> grouped = _groupByDate(filtered);

        return Column(
          children: <Widget>[
            AppHeader(
              title: 'Activity',
              subtitle: '${filtered.length} transactions',
              actions: <Widget>[
                AppIconButton(
                  icon: Icons.refresh_rounded,
                  semanticLabel: 'Refresh activity',
                  onPressed: widget.finance.refresh,
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                color: c.primary,
                onRefresh: widget.finance.refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: ResponsiveFrame(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const SizedBox(height: AppSpacing.s8),
                            AppSearchField(
                              controller: _searchController,
                              hintText: 'Search merchant, category, or note',
                              onChanged: (String val) =>
                                  setState(() => _query = val),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _ActivityFilter.values.map((f) {
                                  final String label = switch (f) {
                                    _ActivityFilter.all => 'All',
                                    _ActivityFilter.income => 'Income',
                                    _ActivityFilter.expenses => 'Expenses',
                                    _ActivityFilter.pending => 'Pending',
                                  };
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSpacing.s8,
                                    ),
                                    child: AppFilterChip(
                                      label: label,
                                      selected: _filter == f,
                                      onTap: () => setState(() => _filter = f),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                          ],
                        ),
                      ),
                    ),
                    if (widget.finance.isRefreshing)
                      SliverToBoxAdapter(
                        child: ResponsiveFrame(
                          child: Column(
                            children: const <Widget>[
                              AppLoadingSkeleton(height: 68),
                              SizedBox(height: AppSpacing.s12),
                              AppLoadingSkeleton(height: 68),
                              SizedBox(height: AppSpacing.s12),
                              AppLoadingSkeleton(height: 68),
                            ],
                          ),
                        ),
                      )
                    else if (widget.finance.loadError != null)
                      SliverToBoxAdapter(
                        child: ResponsiveFrame(
                          child: AppErrorState(
                            title: 'Sync interrupted',
                            message: widget.finance.loadError!,
                            onRetry: widget.finance.refresh,
                          ),
                        ),
                      )
                    else if (filtered.isEmpty)
                      SliverToBoxAdapter(
                        child: ResponsiveFrame(
                          child: AppEmptyState(
                            title: 'No matching transactions',
                            message:
                                'Adjust your search query or clear active filters to view all ledger activity.',
                            icon: Icons.search_off_rounded,
                            actionLabel: 'Reset filters',
                            onAction: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _filter = _ActivityFilter.all;
                              });
                            },
                          ),
                        ),
                      )
                    else
                      SliverList.builder(
                        itemCount: grouped.length,
                        itemBuilder: (BuildContext context, int sectionIdx) {
                          final String groupTitle =
                              grouped.keys.elementAt(sectionIdx);
                          final List<TransactionModel> items =
                              grouped[groupTitle]!;

                          return ResponsiveFrame(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.s24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    groupTitle,
                                    style: t.supportingText.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: c.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s8),
                                  AppSummaryCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s16,
                                      vertical: AppSpacing.s8,
                                    ),
                                    child: Column(
                                      children: List<Widget>.generate(
                                        items.length,
                                        (int i) {
                                          final TransactionModel tx = items[i];
                                          return Column(
                                            children: <Widget>[
                                              AppActivityRow(
                                                title: tx.merchant,
                                                subtitle:
                                                    '${tx.category.label} • ${tx.accountName}',
                                                amount: tx.amount,
                                                icon: tx.category.icon,
                                                statusLabel:
                                                    tx.status == TransactionStatus.pending
                                                        ? 'Pending'
                                                        : null,
                                                masked: masked,
                                                onTap: () =>
                                                    _openReceiptSheet(context, tx),
                                              ),
                                              if (i < items.length - 1)
                                                Divider(color: c.divider),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.s24),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openReceiptSheet(BuildContext context, TransactionModel tx) {
    final c = context.colors;
    final t = context.typography;
    TransactionCategory selectedCategory = tx.category;

    showAppBottomSheet<void>(
      context: context,
      title: tx.merchant,
      subtitle: tx.accountName,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      CurrencyFormatter.format(tx.amount, showPlusSign: true),
                      style: t.largeTitle.copyWith(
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
                if (tx.referenceCode != null) ...<Widget>[
                  Text('Reference: ${tx.referenceCode}', style: t.bodyMedium),
                  const SizedBox(height: AppSpacing.s4),
                ],
                if (tx.note != null) ...<Widget>[
                  Text('Note: ${tx.note}', style: t.bodyMedium),
                  const SizedBox(height: AppSpacing.s16),
                ],
                Text('Category', style: t.labelStrong),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  children: TransactionCategory.values
                      .where((cat) => cat != TransactionCategory.income)
                      .map((TransactionCategory cat) {
                    return AppFilterChip(
                      label: cat.label,
                      selected: selectedCategory == cat,
                      onTap: () {
                        setSheetState(() => selectedCategory = cat);
                        widget.finance.recategorizeTransaction(tx.id, cat);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.s24),
                AppButton(
                  label: 'Close',
                  variant: AppButtonVariant.secondary,
                  expand: true,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
