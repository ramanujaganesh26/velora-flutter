import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velora_finance/app/app.dart';
import 'package:velora_finance/app/configuration/app_preferences.dart';
import 'package:velora_finance/core/services/auth_service.dart';
import 'package:velora_finance/core/services/finance_service.dart';

void main() {
  testWidgets('Golden: Overview light theme', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      VeloraApp(
        authService: AuthSessionService(initialStage: AppAuthStage.authenticated),
        preferences: AppPreferences(initialThemeMode: ThemeMode.light),
        financeService: FinanceService(),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(VeloraApp),
      matchesGoldenFile('goldens/overview_light.png'),
    );
  });

  testWidgets('Golden: Overview dark theme', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      VeloraApp(
        authService: AuthSessionService(initialStage: AppAuthStage.authenticated),
        preferences: AppPreferences(initialThemeMode: ThemeMode.dark),
        financeService: FinanceService(),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(VeloraApp),
      matchesGoldenFile('goldens/overview_dark.png'),
    );
  });

  testWidgets('Golden: Analytics light theme', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      VeloraApp(
        authService: AuthSessionService(initialStage: AppAuthStage.authenticated),
        preferences: AppPreferences(initialThemeMode: ThemeMode.light),
        financeService: FinanceService(),
        initialTabIndex: 2,
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(VeloraApp),
      matchesGoldenFile('goldens/analytics_light.png'),
    );
  });
}
