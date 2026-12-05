import 'package:material_ui/material_ui.dart';

import '../tokens/app_breakpoints.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_elevation.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_typography.dart';

/// Centralized [ThemeExtension] carrying Velora's color, typography, and
/// elevation tokens seamlessly through [ThemeData].
@immutable
class AppTheme extends ThemeExtension<AppTheme> {
  const AppTheme({
    required this.colors,
    required this.typography,
    required this.elevation,
  });

  final AppColors colors;
  final AppTypography typography;
  final AppElevation elevation;

  static final AppTheme light = AppTheme(
    colors: AppColors.light,
    typography: AppTypography.fromColors(AppColors.light),
    elevation: AppElevation.light,
  );

  static final AppTheme dark = AppTheme(
    colors: AppColors.dark,
    typography: AppTypography.fromColors(AppColors.dark),
    elevation: AppElevation.dark,
  );

  @override
  AppTheme copyWith({
    AppColors? colors,
    AppTypography? typography,
    AppElevation? elevation,
  }) {
    final AppColors resolvedColors = colors ?? this.colors;
    return AppTheme(
      colors: resolvedColors,
      typography: typography ?? AppTypography.fromColors(resolvedColors),
      elevation: elevation ?? this.elevation,
    );
  }

  @override
  AppTheme lerp(ThemeExtension<AppTheme>? other, double t) {
    if (other is! AppTheme) return this;
    return AppTheme(
      colors: AppColors.lerp(colors, other.colors, t),
      typography: AppTypography.lerp(typography, other.typography, t),
      elevation: AppElevation.lerp(elevation, other.elevation, t),
    );
  }

  static ThemeData buildThemeData(AppTheme appTheme) {
    final AppColors c = appTheme.colors;
    final bool isDark = c.brightness == Brightness.dark;

    final ColorScheme colorScheme = ColorScheme(
      brightness: c.brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primarySubtle,
      onPrimaryContainer: isDark ? c.primary : c.primaryPressed,
      secondary: c.elevatedSurface,
      onSecondary: c.primaryText,
      secondaryContainer: c.primarySubtle,
      onSecondaryContainer: c.primaryText,
      tertiary: c.success,
      onTertiary: c.onPrimary,
      error: c.error,
      onError: isDark ? c.background : Colors.white,
      errorContainer: c.errorSubtle,
      onErrorContainer: c.error,
      surface: c.surface,
      onSurface: c.primaryText,
      surfaceContainerHighest: c.elevatedSurface,
      onSurfaceVariant: c.secondaryText,
      outline: c.border,
      outlineVariant: c.divider,
      shadow: isDark ? const Color(0xFF05080F) : const Color(0xFF182230),
      scrim: c.scrim,
      inverseSurface: isDark ? AppColors.light.surface : AppColors.dark.surface,
      onInverseSurface:
          isDark ? AppColors.light.primaryText : AppColors.dark.primaryText,
      inversePrimary: c.primary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      fontFamily: AppTypography.bodyFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      textTheme: appTheme.typography.toTextTheme(),
      splashFactory: InkSparkle.splashFactory,
      highlightColor: c.primarySubtle.withValues(alpha: 0.45),
      splashColor: c.primarySubtle.withValues(alpha: 0.55),
      focusColor: c.primary.withValues(alpha: 0.2),
      dividerTheme: DividerThemeData(
        color: c.divider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: appTheme.typography.screenTitle,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBarrierColor: c.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(color: c.border),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[appTheme],
    );
  }
}

extension AppThemeContext on BuildContext {
  AppTheme get appTheme {
    final AppTheme? ext = Theme.of(this).extension<AppTheme>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? AppTheme.dark
        : AppTheme.light;
  }

  AppColors get colors => appTheme.colors;
  AppTypography get typography => appTheme.typography;
  AppElevation get elevation => appTheme.elevation;
  AppBreakpoints get breakpoints => AppBreakpoints.of(this);
  bool get isDark => colors.brightness == Brightness.dark;
}
