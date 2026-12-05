/// Deterministic pure-Dart currency & compact amount formatter.
abstract final class CurrencyFormatter {
  static String format(
    double amount, {
    String symbol = '₹',
    bool showPlusSign = false,
    bool includeDecimals = true,
  }) {
    final bool isNegative = amount < 0;
    final int totalCents = (amount.abs() * 100).round();
    final int wholeUnits = totalCents ~/ 100;
    final int cents = totalCents % 100;

    final String wholeStr = _groupThousands(wholeUnits);
    final String decimalStr = '.${cents.toString().padLeft(2, '0')}';
    final String sign = isNegative
        ? '−'
        : (showPlusSign && totalCents > 0 ? '+' : '');

    return includeDecimals
        ? '$sign$symbol$wholeStr$decimalStr'
        : '$sign$symbol$wholeStr';
  }

  static String compact(double amount, {String symbol = '₹'}) {
    final bool isNegative = amount < 0;
    final double absVal = amount.abs();
    final String prefix = isNegative ? '−$symbol' : symbol;
    if (absVal >= 1000000) {
      return '$prefix${(absVal / 1000000).toStringAsFixed(1)}M';
    }
    if (absVal >= 1000) {
      final double k = absVal / 1000;
      return '$prefix${k.toStringAsFixed(k >= 100 ? 0 : 1)}k';
    }
    return '$prefix${absVal.toStringAsFixed(0)}';
  }

  static String _groupThousands(int value) {
    final String digits = value.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
