import 'package:material_ui/material_ui.dart';

/// Developer-free user appearance & interaction preferences.
///
/// Only exposes System, Light, and Dark appearance modes (no Color Architect
/// or arbitrary accent palette pickers).
class AppPreferences extends ChangeNotifier {
  AppPreferences({
    ThemeMode initialThemeMode = ThemeMode.system,
    bool initialMaskBalances = false,
    bool initialHapticsEnabled = true,
    bool initialPasscodeLock = true,
    bool initialNotificationsEnabled = true,
  })  : _themeMode = initialThemeMode,
        _maskBalances = initialMaskBalances,
        _hapticsEnabled = initialHapticsEnabled,
        _passcodeLock = initialPasscodeLock,
        _notificationsEnabled = initialNotificationsEnabled;

  ThemeMode _themeMode;
  bool _maskBalances;
  bool _hapticsEnabled;
  bool _passcodeLock;
  bool _notificationsEnabled;

  ThemeMode get themeMode => _themeMode;
  bool get maskBalances => _maskBalances;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get passcodeLock => _passcodeLock;
  bool get notificationsEnabled => _notificationsEnabled;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleMaskBalances() {
    _maskBalances = !_maskBalances;
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    notifyListeners();
  }

  void setPasscodeLock(bool value) {
    if (_passcodeLock == value) return;
    _passcodeLock = value;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    notifyListeners();
  }
}
