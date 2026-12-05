import 'package:material_ui/material_ui.dart';

import '../../app/configuration/app_preferences.dart';
import '../../core/design_system/components/components.dart';

/// Clean grouped-list Settings screen supporting System, Light, and Dark
/// appearance modes (with Color Architect completely removed).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
  });

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return ListenableBuilder(
      listenable: preferences,
      builder: (BuildContext context, _) {
        return Scaffold(
          backgroundColor: c.background,
          body: Column(
            children: <Widget>[
              const AppHeader(
                title: 'Settings',
                subtitle: 'Appearance, privacy, and preferences',
                showBack: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.s8,
                    bottom: AppSpacing.s32,
                  ),
                  child: ResponsiveFrame(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const AppSectionHeading(title: 'Appearance'),
                        const SizedBox(height: AppSpacing.s12),
                        AppSummaryCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Theme mode',
                                style: t.componentHeading,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                'Choose System, Light, or Dark appearance.',
                                style: t.supportingText,
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              AppSegmentedControl<ThemeMode>(
                                segments: const <ThemeMode, String>{
                                  ThemeMode.system: 'System',
                                  ThemeMode.light: 'Light',
                                  ThemeMode.dark: 'Dark',
                                },
                                selected: preferences.themeMode,
                                onChanged: preferences.setThemeMode,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        const AppSectionHeading(title: 'Preferences & Security'),
                        const SizedBox(height: AppSpacing.s12),
                        AppSummaryCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: <Widget>[
                              AppSettingsRow(
                                icon: Icons.visibility_off_outlined,
                                title: 'Mask balances',
                                subtitle: 'Hide monetary totals on Overview & Wallet',
                                trailing: Switch.adaptive(
                                  value: preferences.maskBalances,
                                  activeTrackColor: c.primary,
                                  onChanged: (_) =>
                                      preferences.toggleMaskBalances(),
                                ),
                              ),
                              Divider(color: c.divider),
                              AppSettingsRow(
                                icon: Icons.notifications_none_rounded,
                                title: 'Activity alerts',
                                subtitle: 'Notify on card charges and vault transfers',
                                trailing: Switch.adaptive(
                                  value: preferences.notificationsEnabled,
                                  activeTrackColor: c.primary,
                                  onChanged: preferences.setNotificationsEnabled,
                                ),
                              ),
                              Divider(color: c.divider),
                              AppSettingsRow(
                                icon: Icons.vibration_rounded,
                                title: 'Haptic feedback',
                                subtitle: 'Tactile confirmation on primary actions',
                                trailing: Switch.adaptive(
                                  value: preferences.hapticsEnabled,
                                  activeTrackColor: c.primary,
                                  onChanged: preferences.setHapticsEnabled,
                                ),
                              ),
                              Divider(color: c.divider),
                              AppSettingsRow(
                                icon: Icons.lock_outline_rounded,
                                title: 'Passcode lock',
                                subtitle: 'Require unlock when returning to Valence',
                                trailing: Switch.adaptive(
                                  value: preferences.passcodeLock,
                                  activeTrackColor: c.primary,
                                  onChanged: preferences.setPasscodeLock,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s24),
                        const AppSectionHeading(title: 'About Valence'),
                        const SizedBox(height: AppSpacing.s12),
                        AppSummaryCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const VeloraWordmark(iconSize: 28, fontSize: 19),
                              const SizedBox(height: AppSpacing.s12),
                              Text(
                                'Version 1.0.0 • Portfolio Edition',
                                style: t.bodyMedium.copyWith(
                                  color: c.primaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                'All balances, cards, and ledger entries are fictional local simulations for personal finance interface demonstration.',
                                style: t.supportingText,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
