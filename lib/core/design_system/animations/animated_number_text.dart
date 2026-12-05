import 'package:material_ui/material_ui.dart';

import '../../utilities/currency_formatter.dart';
import '../tokens/app_motion.dart';

/// Smoothly animates tabular currency transitions while respecting reduced motion
/// and privacy masking.
class AnimatedNumberText extends StatelessWidget {
  const AnimatedNumberText({
    super.key,
    required this.amount,
    required this.style,
    this.masked = false,
    this.showPlusSign = false,
    this.includeDecimals = true,
    this.symbol = '₹',
  });

  final double amount;
  final TextStyle style;
  final bool masked;
  final bool showPlusSign;
  final bool includeDecimals;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    if (masked) {
      return Semantics(
        label: 'Hidden balance amount',
        child: Text(
          '$symbol•••••',
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    final Duration duration = AppMotion.resolve(context, AppMotion.component);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount),
      duration: duration,
      curve: AppMotion.easeOut,
      builder: (BuildContext context, double value, _) {
        final String formatted = CurrencyFormatter.format(
          value,
          symbol: symbol,
          showPlusSign: showPlusSign,
          includeDecimals: includeDecimals,
        );
        return Text(
          formatted,
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}
