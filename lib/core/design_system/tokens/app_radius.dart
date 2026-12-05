import 'package:material_ui/material_ui.dart';

/// Controlled corner radius tokens.
abstract final class AppRadius {
  static const double sm = 8.0;
  static const double input = 12.0;
  static const double button = 14.0;
  static const double card = 16.0;
  static const double featuredCard = 24.0;
  static const double pill = 999.0;

  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(input));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(button));
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(card));
  static const BorderRadius featuredRadius = BorderRadius.all(Radius.circular(featuredCard));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius pillRadius = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(featuredCard),
  );
}
