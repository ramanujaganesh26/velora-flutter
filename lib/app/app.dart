import 'package:material_ui/material_ui.dart';

import '../core/design_system/components/components.dart';
import '../core/services/auth_service.dart';
import '../core/services/finance_service.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/splash_screen.dart';
import 'configuration/app_preferences.dart';
import 'router/app_shell.dart';

/// Root Velora application configuring light/dark themes, reduced motion,
/// and authentication stage routing.
class VeloraApp extends StatefulWidget {
  const VeloraApp({
    super.key,
    this.preferences,
    this.authService,
    this.financeService,
    this.initialTabIndex = 0,
  });

  final AppPreferences? preferences;
  final AuthSessionService? authService;
  final FinanceService? financeService;
  final int initialTabIndex;

  @override
  State<VeloraApp> createState() => _VeloraAppState();
}

class _VeloraAppState extends State<VeloraApp> {
  late final AppPreferences _preferences;
  late final AuthSessionService _authService;
  late final FinanceService _financeService;
  late final bool _ownsPreferences;
  late final bool _ownsAuth;
  late final bool _ownsFinance;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences ?? AppPreferences();
    _ownsPreferences = widget.preferences == null;

    _authService = widget.authService ?? AuthSessionService();
    _ownsAuth = widget.authService == null;

    _financeService = widget.financeService ?? FinanceService();
    _ownsFinance = widget.financeService == null;
  }

  @override
  void dispose() {
    if (_ownsPreferences) _preferences.dispose();
    if (_ownsAuth) _authService.dispose();
    if (_ownsFinance) _financeService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[_preferences, _authService]),
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Valence',
          debugShowCheckedModeBanner: false,
          themeMode: _preferences.themeMode,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeAnimationDuration: AppMotion.resolve(context, AppMotion.component),
          themeAnimationCurve: AppMotion.easeOut,
          home: AnimatedSwitcher(
            duration: AppMotion.resolve(context, AppMotion.page),
            child: switch (_authService.stage) {
              AppAuthStage.splash => SplashScreen(
                  key: const ValueKey<AppAuthStage>(AppAuthStage.splash),
                  authService: _authService,
                ),
              AppAuthStage.onboarding => OnboardingScreen(
                  key: const ValueKey<AppAuthStage>(AppAuthStage.onboarding),
                  authService: _authService,
                ),
              AppAuthStage.login => LoginScreen(
                  key: const ValueKey<AppAuthStage>(AppAuthStage.login),
                  authService: _authService,
                ),
              AppAuthStage.authenticated => AppShell(
                  key: const ValueKey<AppAuthStage>(AppAuthStage.authenticated),
                  finance: _financeService,
                  preferences: _preferences,
                  authService: _authService,
                  initialTabIndex: widget.initialTabIndex,
                ),
            },
          ),
        );
      },
    );
  }
}
