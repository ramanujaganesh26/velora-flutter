import 'package:material_ui/material_ui.dart';

import '../../app/configuration/app_preferences.dart';
import '../../core/design_system/components/components.dart';
import '../../core/models/finance_models.dart';
import '../../core/services/finance_service.dart';
import '../../core/utilities/currency_formatter.dart';

/// Wallet managing cards, spending limits, freeze controls, and savings goals.
class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    required this.finance,
    required this.preferences,
  });

  final FinanceService finance;
  final AppPreferences preferences;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  int _selectedCardIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final bp = context.breakpoints;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[widget.finance, widget.preferences]),
      builder: (BuildContext context, _) {
        final bool masked = widget.preferences.maskBalances;
        final List<CardModel> cards = widget.finance.cards;
        final int safeIndex = _selectedCardIndex.clamp(0, cards.length - 1);
        final CardModel activeCard = cards[safeIndex];

        final Widget cardsSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppSegmentedControl<int>(
              segments: <int, String>{
                for (int i = 0; i < cards.length; i++)
                  i: '${cards[i].label.split(' ').first} ••${cards[i].lastFour}',
              },
              selected: safeIndex,
              onChanged: (int idx) => setState(() => _selectedCardIndex = idx),
            ),
            const SizedBox(height: AppSpacing.s16),
            _EditorialDebitCard(card: activeCard, masked: masked),
            const SizedBox(height: AppSpacing.s16),
            AppSummaryCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (activeCard.isFrozen) ...<Widget>[
                    const AppNotificationBanner(
                      message:
                          'Card is temporarily frozen. New charges are blocked.',
                      icon: Icons.ac_unit_rounded,
                      isWarning: true,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                  ],
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Freeze card', style: t.componentHeading),
                            Text(
                              'Instantly pause new card authorizations',
                              style: t.supportingText,
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: activeCard.isFrozen,
                        activeTrackColor: c.primary,
                        onChanged: (_) =>
                            widget.finance.toggleCardFreeze(activeCard.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Divider(color: c.divider),
                  const SizedBox(height: AppSpacing.s16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('Monthly limit', style: t.componentHeading),
                      Text(
                        CurrencyFormatter.format(
                          activeCard.monthlyLimit,
                          includeDecimals: false,
                        ),
                        style: t.figureRow,
                      ),
                    ],
                  ),
                  Slider(
                    value: activeCard.monthlyLimit.clamp(500, 10000),
                    min: 500,
                    max: 10000,
                    divisions: 19,
                    activeColor: c.primary,
                    onChanged: (double v) =>
                        widget.finance.updateCardLimit(activeCard.id, v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Spent ${CurrencyFormatter.format(activeCard.monthlySpent, includeDecimals: false)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.supportingText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        '${(activeCard.limitProgress * 100).round()}% of limit',
                        style: t.supportingText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );

        final Widget goalsSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const AppSectionHeading(title: 'Savings goals'),
            const SizedBox(height: AppSpacing.s12),
            ...widget.finance.goals.map((SavingsGoalModel goal) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: AppSummaryCard(
                  child: Row(
                    children: <Widget>[
                      AppProgressIndicator(
                        progress: goal.progress,
                        circular: true,
                        size: 62,
                        strokeWidth: 6,
                        center: Text(
                          '${(goal.progress * 100).round()}%',
                          style: t.supportingText.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(goal.title, style: t.componentHeading),
                            const SizedBox(height: 2),
                            Text(
                              masked
                                  ? '₹•••• of ₹••••'
                                  : '${CurrencyFormatter.format(goal.savedAmount, includeDecimals: false)} of ${CurrencyFormatter.format(goal.targetAmount, includeDecimals: false)}',
                              style: t.bodyMedium,
                            ),
                            Text(goal.targetDateLabel, style: t.supportingText),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      AppButton(
                        label: 'Add',
                        size: AppButtonSize.compact,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _openDepositSheet(context, goal),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );

        return Column(
          children: <Widget>[
            const AppHeader(
              title: 'Wallet',
              subtitle: 'Cards, spending limits, and vaults',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppSpacing.s8,
                  bottom: AppSpacing.s32,
                ),
                child: ResponsiveFrame(
                  child: bp.twoColumnLayout
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: cardsSection),
                            const SizedBox(width: AppSpacing.s24),
                            Expanded(child: goalsSection),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            cardsSection,
                            const SizedBox(height: AppSpacing.s24),
                            goalsSection,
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

  void _openDepositSheet(BuildContext context, SavingsGoalModel goal) {
    final TextEditingController amountCtrl = TextEditingController(text: '250');
    String? error;

    showAppBottomSheet<void>(
      context: context,
      title: 'Deposit to ${goal.title}',
      subtitle:
          'Available checking: ${CurrencyFormatter.format(widget.finance.checkingBalance)}',
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppTextInput(
                  label: 'Deposit amount (INR)',
                  controller: amountCtrl,
                  errorText: error,
                  prefixIcon: Icons.currency_rupee_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: AppSpacing.s24),
                AppButton(
                  label: 'Confirm deposit',
                  expand: true,
                  onPressed: () {
                    final double? amount = double.tryParse(amountCtrl.text.trim());
                    if (amount == null || amount <= 0) {
                      setSheetState(() => error = 'Enter a valid amount.');
                      return;
                    }
                    final bool ok =
                        widget.finance.contributeToGoal(goal.id, amount);
                    if (!ok) {
                      setSheetState(
                        () => error = 'Exceeds available checking balance.',
                      );
                      return;
                    }
                    Navigator.of(sheetContext).pop();
                    showAppToast(
                      context,
                      message:
                          'Added ${CurrencyFormatter.format(amount)} to ${goal.title}',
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
}

class _EditorialDebitCard extends StatelessWidget {
  const _EditorialDebitCard({
    required this.card,
    required this.masked,
  });

  final CardModel card;
  final bool masked;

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
          color: card.isFrozen
              ? c.warning.withValues(alpha: 0.65)
              : (c.brightness == Brightness.dark
                  ? c.border
                  : const Color(0xFF283344)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const VeloraBrandMark(size: 24, badged: false, onDark: true),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  card.label,
                  style: t.componentHeading.copyWith(
                    color: c.cardVesselForeground,
                  ),
                ),
              ),
              AppStatusIndicator(
                label: card.isFrozen
                    ? 'Frozen'
                    : (card.isVirtual ? 'Virtual' : 'Physical'),
                tone: card.isFrozen ? AppStatusTone.warning : AppStatusTone.primary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          Text(
            masked ? '••••  ••••  ••••  ••••' : '••••  ••••  ••••  ${card.lastFour}',
            style: t.figureMedium.copyWith(
              color: c.cardVesselForeground,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Expires',
                    style: t.supportingText.copyWith(
                      color: c.cardVesselSecondary,
                    ),
                  ),
                  Text(
                    card.expiry,
                    style: t.bodyMedium.copyWith(
                      color: c.cardVesselForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                card.network,
                style: t.sectionHeading.copyWith(
                  color: c.cardVesselForeground,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
