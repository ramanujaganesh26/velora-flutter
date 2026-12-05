import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Velora across Light and Dark appearance modes.
///
/// Built around an 80% neutral / 15% supporting surface / 5% primary accent
/// hierarchy. Widgets must consume these tokens via `context.colors` rather
/// than hardcoding raw hex values.
@immutable
class AppColors {
  const AppColors({
    required this.brightness,
    required this.primary,
    required this.primaryPressed,
    required this.primarySubtle,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.elevatedSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.mutedText,
    required this.border,
    required this.divider,
    required this.success,
    required this.successSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.error,
    required this.errorSubtle,
    required this.information,
    required this.informationSubtle,
    required this.scrim,
    required this.cardVesselBackground,
    required this.cardVesselForeground,
    required this.cardVesselSecondary,
    required this.chartPositive,
    required this.chartNegative,
    required this.chartSeries,
  });

  final Brightness brightness;

  // Brand Accent
  final Color primary;
  final Color primaryPressed;
  final Color primarySubtle;
  final Color onPrimary;

  // Neutral Canvas & Surfaces
  final Color background;
  final Color surface;
  final Color elevatedSurface;

  // Typography Hierarchy
  final Color primaryText;
  final Color secondaryText;
  final Color mutedText;

  // Structural Hairlines
  final Color border;
  final Color divider;

  // Semantic Status
  final Color success;
  final Color successSubtle;
  final Color warning;
  final Color warningSubtle;
  final Color error;
  final Color errorSubtle;
  final Color information;
  final Color informationSubtle;

  // Overlays & Editorial Card Vessel
  final Color scrim;
  final Color cardVesselBackground;
  final Color cardVesselForeground;
  final Color cardVesselSecondary;

  // Controlled Chart Series (no rainbow palettes)
  final Color chartPositive;
  final Color chartNegative;
  final List<Color> chartSeries;

  static const AppColors light = AppColors(
    brightness: Brightness.light,
    primary: Color(0xFF635BDB),
    primaryPressed: Color(0xFF5148C7),
    primarySubtle: Color(0xFFEEECFF),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFFFFFFF),
    primaryText: Color(0xFF182230),
    secondaryText: Color(0xFF667085),
    mutedText: Color(0xFF98A2B3),
    border: Color(0xFFE4E7EC),
    divider: Color(0xFFEAECF0),
    success: Color(0xFF16865C),
    successSubtle: Color(0xFFE8F5EF),
    warning: Color(0xFFB76E00),
    warningSubtle: Color(0xFFFEF3E2),
    error: Color(0xFFD92D20),
    errorSubtle: Color(0xFFFDECEB),
    information: Color(0xFF2563EB),
    informationSubtle: Color(0xFFEBF2FE),
    scrim: Color(0x66182230),
    cardVesselBackground: Color(0xFF182230),
    cardVesselForeground: Color(0xFFF5F7FA),
    cardVesselSecondary: Color(0xFFA6B0C0),
    chartPositive: Color(0xFF635BDB),
    chartNegative: Color(0xFF98A2B3),
    chartSeries: <Color>[
      Color(0xFF635BDB),
      Color(0xFF2563EB),
      Color(0xFF16865C),
      Color(0xFFB76E00),
      Color(0xFF667085),
    ],
  );

  static const AppColors dark = AppColors(
    brightness: Brightness.dark,
    primary: Color(0xFFA39BFF),
    primaryPressed: Color(0xFF8C82F8),
    primarySubtle: Color(0xFF232140),
    onPrimary: Color(0xFF0D111A),
    background: Color(0xFF0D111A),
    surface: Color(0xFF161C27),
    elevatedSurface: Color(0xFF202838),
    primaryText: Color(0xFFF5F7FA),
    secondaryText: Color(0xFFA6B0C0),
    mutedText: Color(0xFF78869B),
    border: Color(0xFF2C3545),
    divider: Color(0xFF222A39),
    success: Color(0xFF6DD5A2),
    successSubtle: Color(0xFF172D27),
    warning: Color(0xFFF4B860),
    warningSubtle: Color(0xFF2F261A),
    error: Color(0xFFFF8585),
    errorSubtle: Color(0xFF331E24),
    information: Color(0xFF7AA7FF),
    informationSubtle: Color(0xFF1B2740),
    scrim: Color(0x9905080F),
    cardVesselBackground: Color(0xFF1A2232),
    cardVesselForeground: Color(0xFFF5F7FA),
    cardVesselSecondary: Color(0xFFA6B0C0),
    chartPositive: Color(0xFFA39BFF),
    chartNegative: Color(0xFF78869B),
    chartSeries: <Color>[
      Color(0xFFA39BFF),
      Color(0xFF7AA7FF),
      Color(0xFF6DD5A2),
      Color(0xFFF4B860),
      Color(0xFFA6B0C0),
    ],
  );

  static AppColors lerp(AppColors a, AppColors b, double t) {
    return AppColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      primary: Color.lerp(a.primary, b.primary, t)!,
      primaryPressed: Color.lerp(a.primaryPressed, b.primaryPressed, t)!,
      primarySubtle: Color.lerp(a.primarySubtle, b.primarySubtle, t)!,
      onPrimary: Color.lerp(a.onPrimary, b.onPrimary, t)!,
      background: Color.lerp(a.background, b.background, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      elevatedSurface: Color.lerp(a.elevatedSurface, b.elevatedSurface, t)!,
      primaryText: Color.lerp(a.primaryText, b.primaryText, t)!,
      secondaryText: Color.lerp(a.secondaryText, b.secondaryText, t)!,
      mutedText: Color.lerp(a.mutedText, b.mutedText, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      divider: Color.lerp(a.divider, b.divider, t)!,
      success: Color.lerp(a.success, b.success, t)!,
      successSubtle: Color.lerp(a.successSubtle, b.successSubtle, t)!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      warningSubtle: Color.lerp(a.warningSubtle, b.warningSubtle, t)!,
      error: Color.lerp(a.error, b.error, t)!,
      errorSubtle: Color.lerp(a.errorSubtle, b.errorSubtle, t)!,
      information: Color.lerp(a.information, b.information, t)!,
      informationSubtle: Color.lerp(a.informationSubtle, b.informationSubtle, t)!,
      scrim: Color.lerp(a.scrim, b.scrim, t)!,
      cardVesselBackground: Color.lerp(a.cardVesselBackground, b.cardVesselBackground, t)!,
      cardVesselForeground: Color.lerp(a.cardVesselForeground, b.cardVesselForeground, t)!,
      cardVesselSecondary: Color.lerp(a.cardVesselSecondary, b.cardVesselSecondary, t)!,
      chartPositive: Color.lerp(a.chartPositive, b.chartPositive, t)!,
      chartNegative: Color.lerp(a.chartNegative, b.chartNegative, t)!,
      chartSeries: List<Color>.generate(
        a.chartSeries.length,
        (int i) => Color.lerp(a.chartSeries[i], b.chartSeries[i], t)!,
      ),
    );
  }
}
