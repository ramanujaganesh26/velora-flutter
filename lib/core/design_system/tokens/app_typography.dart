import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Centralized Velora typography scale.
///
/// Uses bundled variable font assets:
/// - **Manrope** for application branding, display headlines, and tabular
///   financial figures.
/// - **Inter** for UI labels, navigation, forms, and body copy.
@immutable
class AppTypography {
  const AppTypography({
    required this.display,
    required this.largeTitle,
    required this.screenTitle,
    required this.sectionHeading,
    required this.componentHeading,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.supportingText,
    required this.navLabel,
    required this.labelStrong,
    required this.figureHero,
    required this.figureLarge,
    required this.figureMedium,
    required this.figureRow,
  });

  static const String displayFamily = 'Manrope';
  static const String bodyFamily = 'Inter';

  final TextStyle display; // 40sp Bold
  final TextStyle largeTitle; // 32sp Bold
  final TextStyle screenTitle; // 26sp SemiBold
  final TextStyle sectionHeading; // 20sp SemiBold
  final TextStyle componentHeading; // 16sp SemiBold
  final TextStyle bodyLarge; // 16sp Regular
  final TextStyle bodyMedium; // 14sp Regular
  final TextStyle supportingText; // 12sp Regular
  final TextStyle navLabel; // 11.5sp Medium
  final TextStyle labelStrong; // 14sp Medium/SemiBold

  // Tabular numeric figures (Manrope + tnum)
  final TextStyle figureHero;
  final TextStyle figureLarge;
  final TextStyle figureMedium;
  final TextStyle figureRow;

  static const List<FontFeature> _tnum = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static List<FontVariation> _wght(double weight) => <FontVariation>[
        FontVariation.weight(weight),
      ];

  factory AppTypography.fromColors(AppColors c) {
    return AppTypography(
      display: TextStyle(
        fontFamily: displayFamily,
        fontSize: 40,
        height: 1.12,
        letterSpacing: -1.0,
        fontWeight: FontWeight.w700,
        fontVariations: _wght(700),
        color: c.primaryText,
      ),
      largeTitle: TextStyle(
        fontFamily: displayFamily,
        fontSize: 32,
        height: 1.16,
        letterSpacing: -0.7,
        fontWeight: FontWeight.w700,
        fontVariations: _wght(700),
        color: c.primaryText,
      ),
      screenTitle: TextStyle(
        fontFamily: displayFamily,
        fontSize: 26,
        height: 1.22,
        letterSpacing: -0.45,
        fontWeight: FontWeight.w600,
        fontVariations: _wght(600),
        color: c.primaryText,
      ),
      sectionHeading: TextStyle(
        fontFamily: displayFamily,
        fontSize: 20,
        height: 1.28,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w600,
        fontVariations: _wght(600),
        color: c.primaryText,
      ),
      componentHeading: TextStyle(
        fontFamily: displayFamily,
        fontSize: 16,
        height: 1.32,
        letterSpacing: -0.15,
        fontWeight: FontWeight.w600,
        fontVariations: _wght(600),
        color: c.primaryText,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 16,
        height: 1.50,
        letterSpacing: 0.0,
        fontWeight: FontWeight.w400,
        fontVariations: _wght(400),
        color: c.primaryText,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        height: 1.46,
        letterSpacing: 0.05,
        fontWeight: FontWeight.w400,
        fontVariations: _wght(400),
        color: c.secondaryText,
      ),
      supportingText: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 12,
        height: 1.40,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w400,
        fontVariations: _wght(400),
        color: c.secondaryText,
      ),
      navLabel: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 11.5,
        height: 1.20,
        letterSpacing: 0.15,
        fontWeight: FontWeight.w500,
        fontVariations: _wght(500),
        color: c.secondaryText,
      ),
      labelStrong: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        height: 1.30,
        letterSpacing: 0.0,
        fontWeight: FontWeight.w600,
        fontVariations: _wght(600),
        color: c.primaryText,
      ),
      figureHero: TextStyle(
        fontFamily: displayFamily,
        fontSize: 36,
        height: 1.12,
        letterSpacing: -0.9,
        fontWeight: FontWeight.w700,
        fontVariations: _wght(700),
        fontFeatures: _tnum,
        color: c.primaryText,
      ),
      figureLarge: TextStyle(
        fontFamily: displayFamily,
        fontSize: 24,
        height: 1.20,
        letterSpacing: -0.45,
        fontWeight: FontWeight.w700,
        fontVariations: _wght(700),
        fontFeatures: _tnum,
        color: c.primaryText,
      ),
      figureMedium: TextStyle(
        fontFamily: displayFamily,
        fontSize: 18,
        height: 1.25,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w600,
        fontVariations: _wght(600),
        fontFeatures: _tnum,
        color: c.primaryText,
      ),
      figureRow: TextStyle(
        fontFamily: displayFamily,
        fontSize: 15,
        height: 1.30,
        letterSpacing: -0.15,
        fontWeight: FontWeight.w600,
        fontVariations: _wght(600),
        fontFeatures: _tnum,
        color: c.primaryText,
      ),
    );
  }

  TextTheme toTextTheme() {
    return TextTheme(
      displayLarge: display,
      displayMedium: largeTitle,
      headlineMedium: screenTitle,
      titleLarge: sectionHeading,
      titleMedium: componentHeading,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: supportingText,
      labelLarge: labelStrong,
      labelMedium: navLabel,
      labelSmall: supportingText,
    );
  }

  static AppTypography lerp(AppTypography a, AppTypography b, double t) {
    return AppTypography(
      display: TextStyle.lerp(a.display, b.display, t)!,
      largeTitle: TextStyle.lerp(a.largeTitle, b.largeTitle, t)!,
      screenTitle: TextStyle.lerp(a.screenTitle, b.screenTitle, t)!,
      sectionHeading: TextStyle.lerp(a.sectionHeading, b.sectionHeading, t)!,
      componentHeading: TextStyle.lerp(a.componentHeading, b.componentHeading, t)!,
      bodyLarge: TextStyle.lerp(a.bodyLarge, b.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(a.bodyMedium, b.bodyMedium, t)!,
      supportingText: TextStyle.lerp(a.supportingText, b.supportingText, t)!,
      navLabel: TextStyle.lerp(a.navLabel, b.navLabel, t)!,
      labelStrong: TextStyle.lerp(a.labelStrong, b.labelStrong, t)!,
      figureHero: TextStyle.lerp(a.figureHero, b.figureHero, t)!,
      figureLarge: TextStyle.lerp(a.figureLarge, b.figureLarge, t)!,
      figureMedium: TextStyle.lerp(a.figureMedium, b.figureMedium, t)!,
      figureRow: TextStyle.lerp(a.figureRow, b.figureRow, t)!,
    );
  }
}
