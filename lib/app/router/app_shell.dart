import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/components.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/finance_service.dart';
import '../../features/activity/activity_screen.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/wallet/wallet_screen.dart';
import '../configuration/app_preferences.dart';

/// Adaptive application navigation shell switching seamlessly between
/// [AppBottomNav] on compact viewports and [AppNavRail] on wide screens.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.finance,
    required this.preferences,
    required this.authService,
    this.initialTabIndex = 0,
  });

  final FinanceService finance;
  final AppPreferences preferences;
  final AuthSessionService authService;
  final int initialTabIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex = widget.initialTabIndex;

  static const List<AppNavItem> _navItems = <AppNavItem>[
    AppNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavItem(
      label: 'Activity',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
    ),
    AppNavItem(
      label: 'Analytics',
      icon: Icons.insert_chart_outlined_rounded,
      selectedIcon: Icons.insert_chart_rounded,
    ),
    AppNavItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    AppNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  void _openSettings() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => SettingsScreen(preferences: widget.preferences),
      ),
    );
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bp = context.breakpoints;

    final Widget pages = IndexedStack(
      index: _selectedIndex,
      children: <Widget>[
        DashboardScreen(
          finance: widget.finance,
          preferences: widget.preferences,
          onNavigateTab: _selectTab,
          onOpenSettings: _openSettings,
        ),
        ActivityScreen(
          finance: widget.finance,
          preferences: widget.preferences,
        ),
        AnalyticsScreen(
          finance: widget.finance,
          preferences: widget.preferences,
        ),
        WalletScreen(
          finance: widget.finance,
          preferences: widget.preferences,
        ),
        ProfileScreen(
          finance: widget.finance,
          authService: widget.authService,
          onOpenSettings: _openSettings,
        ),
      ],
    );

    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop && _selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
        }
      },
      child: bp.useNavigationRail
          ? Scaffold(
              backgroundColor: c.background,
              body: Row(
                children: <Widget>[
                  AppNavRail(
                    items: _navItems,
                    selectedIndex: _selectedIndex,
                    onSelected: _selectTab,
                    footer: AppButton(
                      label: 'Settings',
                      variant: AppButtonVariant.secondary,
                      leadingIcon: Icons.settings_outlined,
                      expand: true,
                      onPressed: _openSettings,
                    ),
                  ),
                  Expanded(child: pages),
                ],
              ),
            )
          : Scaffold(
              backgroundColor: c.background,
              body: pages,
              bottomNavigationBar: AppBottomNav(
                items: _navItems,
                selectedIndex: _selectedIndex,
                onSelected: _selectTab,
              ),
            ),
    );
  }
}
