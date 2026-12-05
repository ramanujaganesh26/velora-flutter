import 'package:material_ui/material_ui.dart';

/// Border-first elevation tokens keeping shadows restrained and low-alpha.
@immutable
class AppElevation {
  const AppElevation({
    required this.none,
    required this.subtle,
    required this.floating,
  });

  final List<BoxShadow> none;
  final List<BoxShadow> subtle;
  final List<BoxShadow> floating;

  static const AppElevation light = AppElevation(
    none: <BoxShadow>[],
    subtle: <BoxShadow>[
      BoxShadow(
        color: Color(0x0A182230),
        blurRadius: 12,
        spreadRadius: -2,
        offset: Offset(0, 4),
      ),
    ],
    floating: <BoxShadow>[
      BoxShadow(
        color: Color(0x14182230),
        blurRadius: 24,
        spreadRadius: -4,
        offset: Offset(0, 10),
      ),
    ],
  );

  static const AppElevation dark = AppElevation(
    none: <BoxShadow>[],
    subtle: <BoxShadow>[
      BoxShadow(
        color: Color(0x3305080F),
        blurRadius: 12,
        spreadRadius: -2,
        offset: Offset(0, 4),
      ),
    ],
    floating: <BoxShadow>[
      BoxShadow(
        color: Color(0x5905080F),
        blurRadius: 24,
        spreadRadius: -4,
        offset: Offset(0, 12),
      ),
    ],
  );

  static AppElevation lerp(AppElevation a, AppElevation b, double t) {
    return t < 0.5 ? a : b;
  }
}
