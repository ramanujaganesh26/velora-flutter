import 'package:material_ui/material_ui.dart';

/// Standardized 4dp spacing rhythm: 4, 8, 12, 16, 20, 24, 32, 40, 48.
abstract final class AppSpacing {
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  static const double minTouchTarget = 48.0;

  static const EdgeInsets cardPadding = EdgeInsets.all(s20);
  static const EdgeInsets featuredCardPadding = EdgeInsets.all(s24);
  static const EdgeInsets sheetPadding = EdgeInsets.fromLTRB(s24, s12, s24, s24);
}
