import 'package:material_ui/material_ui.dart';

enum AppAuthStage {
  splash,
  onboarding,
  login,
  authenticated,
}

/// Manages session flow across Splash, Onboarding, Login, and Authenticated app.
class AuthSessionService extends ChangeNotifier {
  AuthSessionService({
    AppAuthStage initialStage = AppAuthStage.splash,
  }) : _stage = initialStage;

  AppAuthStage _stage;
  bool _hasCompletedOnboarding = false;

  AppAuthStage get stage => _stage;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  void finishSplash() {
    if (_stage != AppAuthStage.splash) return;
    _stage = _hasCompletedOnboarding
        ? AppAuthStage.login
        : AppAuthStage.onboarding;
    notifyListeners();
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    _stage = AppAuthStage.login;
    notifyListeners();
  }

  void signIn() {
    _hasCompletedOnboarding = true;
    _stage = AppAuthStage.authenticated;
    notifyListeners();
  }

  void signOut() {
    _stage = AppAuthStage.login;
    notifyListeners();
  }
}
