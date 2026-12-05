import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velora_finance/app/app.dart';
import 'package:velora_finance/app/configuration/app_preferences.dart';
import 'package:velora_finance/core/design_system/components/components.dart';
import 'package:velora_finance/core/services/auth_service.dart';
import 'package:velora_finance/core/services/finance_service.dart';
import 'package:velora_finance/core/utilities/currency_formatter.dart';

double _contrastRatio(Color fg, Color bg) {
  double ch(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double lum(Color col) =>
      0.2126 * ch(col.r) + 0.7152 * ch(col.g) + 0.0722 * ch(col.b);
  final double l1 = math.max(lum(fg), lum(bg));
  final double l2 = math.min(lum(fg), lum(bg));
  return (l1 + 0.05) / (l2 + 0.05);
}

void main() {
  group('Velora Design System Tokens', () {
    test('match required light and dark color specifications', () {
      expect(AppColors.light.primary, const Color(0xFF635BDB));
      expect(AppColors.light.primaryPressed, const Color(0xFF5148C7));
      expect(AppColors.light.primarySubtle, const Color(0xFFEEECFF));
      expect(AppColors.light.background, const Color(0xFFF5F6F8));
      expect(AppColors.light.surface, const Color(0xFFFFFFFF));
      expect(AppColors.light.primaryText, const Color(0xFF182230));
      expect(AppColors.light.secondaryText, const Color(0xFF667085));
      expect(AppColors.light.error, const Color(0xFFD92D20));

      expect(AppColors.dark.primary, const Color(0xFFA39BFF));
      expect(AppColors.dark.background, const Color(0xFF0D111A));
      expect(AppColors.dark.surface, const Color(0xFF161C27));
      expect(AppColors.dark.elevatedSurface, const Color(0xFF202838));
      expect(AppColors.dark.primaryText, const Color(0xFFF5F7FA));
      expect(AppColors.dark.secondaryText, const Color(0xFFA6B0C0));
      expect(AppColors.dark.error, const Color(0xFFFF8585));
    });

    test('maintain accessible WCAG AA contrast ratios', () {
      expect(
        _contrastRatio(AppColors.light.primaryText, AppColors.light.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppColors.light.secondaryText,
          AppColors.light.background,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.light.onPrimary, AppColors.light.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.light.error, AppColors.light.surface),
        greaterThanOrEqualTo(4.5),
      );

      expect(
        _contrastRatio(AppColors.dark.primaryText, AppColors.dark.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.dark.secondaryText, AppColors.dark.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.dark.onPrimary, AppColors.dark.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.dark.error, AppColors.dark.surface),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('define Manrope display and Inter body typography hierarchy', () {
      final typo = AppTypography.fromColors(AppColors.light);
      expect(typo.display.fontFamily, 'Manrope');
      expect(typo.display.fontSize, 40);
      expect(typo.largeTitle.fontSize, 32);
      expect(typo.screenTitle.fontSize, 26);
      expect(typo.sectionHeading.fontSize, 20);
      expect(typo.componentHeading.fontSize, 16);
      expect(typo.bodyLarge.fontFamily, 'Inter');
      expect(typo.bodyLarge.fontSize, 16);
      expect(typo.bodyMedium.fontSize, 14);
      expect(typo.supportingText.fontSize, 12);
      expect(
        typo.figureHero.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(CurrencyFormatter.format(48920.65), '₹48,920.65');
      expect(CurrencyFormatter.compact(7500), '₹7.5k');
    });
  });

  group('Auth & Onboarding Flow', () {
    testWidgets('progresses from Splash -> Onboarding -> Login -> Dashboard', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final auth = AuthSessionService(initialStage: AppAuthStage.splash);
      await tester.pumpWidget(VeloraApp(authService: auth));
      expect(find.text('Valence'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.text('Clarity across every account'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to Valence'), findsOneWidget);

      // Test inline email validation.
      await tester.enterText(find.byType(TextField).first, 'invalid-email');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      // Sign in with demo passcode button.
      await tester.tap(find.text('Continue with Demo Passcode'));
      await tester.pumpAndSettle();
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Total net worth'), findsOneWidget);
    });
  });

  group('Core App Navigation, Features & Color Architect Removal', () {
    testWidgets(
      'navigates all 5 destinations, filters activity, freezes card, and switches themes',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final auth = AuthSessionService(
          initialStage: AppAuthStage.authenticated,
        );
        final prefs = AppPreferences(initialThemeMode: ThemeMode.light);
        final finance = FinanceService();

        await tester.pumpWidget(
          VeloraApp(
            authService: auth,
            preferences: prefs,
            financeService: finance,
          ),
        );
        await tester.pumpAndSettle();

        // Color Architect must be completely absent.
        expect(find.textContaining('Color Architect'), findsNothing);
        expect(find.textContaining('Design Lab'), findsNothing);

        // Overview -> verify RAM greeting & toggle balance mask.
        expect(find.text('Welcome back, RAM'), findsOneWidget);
        await tester.tap(find.text('Hide'));
        await tester.pumpAndSettle();
        expect(find.text('Show'), findsOneWidget);
        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();

        // Switch to Activity tab and search -> verify empty state -> reset.
        await tester.tap(find.text('Activity'));
        await tester.pumpAndSettle();
        expect(find.text('Kestrel Coffee Roasters'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField).first,
          'nonexistent-query',
        );
        await tester.pumpAndSettle();
        expect(find.text('No matching transactions'), findsOneWidget);

        await tester.tap(find.text('Reset filters'));
        await tester.pumpAndSettle();
        expect(find.text('Kestrel Coffee Roasters'), findsOneWidget);

        // Switch to Analytics tab.
        await tester.tap(find.text('Analytics'));
        await tester.pumpAndSettle();
        expect(find.byType(AppCashflowChart), findsOneWidget);
        expect(find.byType(AppCategoryChart), findsOneWidget);

        // Switch to Wallet tab and freeze active card.
        await tester.tap(find.text('Wallet'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();
        expect(finance.cards.first.isFrozen, isTrue);

        // Switch to Profile -> verify RAM -> open Settings -> verify only System/Light/Dark.
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('RAM'), findsOneWidget);
        expect(find.text('ram@valence.demo'), findsOneWidget);
        await tester.tap(find.text('Settings & appearance'));
        await tester.pumpAndSettle();

        expect(find.text('System'), findsOneWidget);
        expect(find.text('Light'), findsOneWidget);
        expect(find.text('Dark'), findsOneWidget);
        expect(find.textContaining('Color Architect'), findsNothing);

        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();
        expect(prefs.themeMode, ThemeMode.dark);
      },
    );
  });

  group('Responsive & Accessibility Verification', () {
    testWidgets(
      'renders cleanly across compact, landscape, and tablet layouts without overflow',
      (WidgetTester tester) async {
        final auth = AuthSessionService(
          initialStage: AppAuthStage.authenticated,
        );

        // Compact mobile (360x760)
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(VeloraApp(authService: auth));
        await tester.pumpAndSettle();
        expect(find.byType(AppBottomNav), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Landscape mobile (812x375)
        tester.view.physicalSize = const Size(812, 375);
        await tester.pumpAndSettle();
        expect(find.byType(AppNavRail), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Tablet wide (1024x768)
        tester.view.physicalSize = const Size(1024, 768);
        await tester.pumpAndSettle();
        expect(find.byType(AppNavRail), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.reset();
      },
    );

    testWidgets('respects reduced motion and 1.5x accessibility text scale', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final auth = AuthSessionService(initialStage: AppAuthStage.authenticated);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
            textScaler: TextScaler.linear(1.5),
          ),
          child: VeloraApp(authService: auth),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final ctx = tester.element(find.text('Overview'));
      expect(AppMotion.reduceMotion(ctx), isTrue);
      expect(AppMotion.resolve(ctx, AppMotion.page), Duration.zero);
    });
  });
}
