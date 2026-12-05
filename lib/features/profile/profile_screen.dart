import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/components.dart';
import '../../core/models/finance_models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/finance_service.dart';

/// User profile screen with account identity, inline edit sheet, and Settings entry.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.finance,
    required this.authService,
    required this.onOpenSettings,
  });

  final FinanceService finance;
  final AuthSessionService authService;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return ListenableBuilder(
      listenable: finance,
      builder: (BuildContext context, _) {
        final UserProfileModel profile = finance.profile;

        return Column(
          children: <Widget>[
            AppHeader(
              title: 'Profile',
              actions: <Widget>[
                AppIconButton(
                  icon: Icons.settings_outlined,
                  semanticLabel: 'Open settings',
                  onPressed: onOpenSettings,
                ),
              ],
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
                      AppSummaryCard(
                        child: Row(
                          children: <Widget>[
                            AppProfileAvatar(initials: profile.initials, size: 60),
                            const SizedBox(width: AppSpacing.s16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(profile.fullName, style: t.sectionHeading),
                                  const SizedBox(height: 2),
                                  Text(profile.email, style: t.bodyMedium),
                                  const SizedBox(height: AppSpacing.s8),
                                  AppStatusIndicator(
                                    label: profile.tierLabel,
                                    tone: AppStatusTone.primary,
                                  ),
                                ],
                              ),
                            ),
                            AppIconButton(
                              icon: Icons.edit_outlined,
                              semanticLabel: 'Edit profile details',
                              onPressed: () => _openEditProfileSheet(context, profile),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      const AppSectionHeading(title: 'Account information'),
                      const SizedBox(height: AppSpacing.s12),
                      AppSummaryCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: <Widget>[
                            AppSettingsRow(
                              icon: Icons.phone_outlined,
                              title: 'Phone number',
                              subtitle: profile.phone,
                              onTap: () => _openEditProfileSheet(context, profile),
                            ),
                            Divider(color: c.divider),
                            AppSettingsRow(
                              icon: Icons.account_balance_outlined,
                              title: 'Base currency',
                              subtitle: '${profile.currencyCode} • India',
                            ),
                            Divider(color: c.divider),
                            AppSettingsRow(
                              icon: Icons.verified_user_outlined,
                              title: 'Membership',
                              subtitle: profile.memberSince,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      AppSummaryCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: <Widget>[
                            AppSettingsRow(
                              icon: Icons.tune_rounded,
                              title: 'Settings & appearance',
                              subtitle: 'System, Light, or Dark mode and security',
                              onTap: onOpenSettings,
                            ),
                            Divider(color: c.divider),
                            AppSettingsRow(
                              icon: Icons.logout_rounded,
                              title: 'Sign out',
                              destructive: true,
                              onTap: () async {
                                final bool confirmed =
                                    await showAppConfirmationDialog(
                                  context: context,
                                  title: 'Sign out of Valence?',
                                  message:
                                      'Your fictional session data remains stored locally for your next sign-in.',
                                  confirmLabel: 'Sign out',
                                  destructive: true,
                                );
                                if (confirmed) {
                                  authService.signOut();
                                }
                              },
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
        );
      },
    );
  }

  void _openEditProfileSheet(BuildContext context, UserProfileModel profile) {
    final TextEditingController nameCtrl =
        TextEditingController(text: profile.fullName);
    final TextEditingController emailCtrl =
        TextEditingController(text: profile.email);
    final TextEditingController phoneCtrl =
        TextEditingController(text: profile.phone);
    String? error;

    showAppBottomSheet<void>(
      context: context,
      title: 'Edit profile',
      subtitle: 'Update your display identity for this workspace.',
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppTextInput(
                  label: 'Full name',
                  controller: nameCtrl,
                  errorText: error,
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppTextInput(
                  label: 'Email',
                  controller: emailCtrl,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppTextInput(
                  label: 'Phone',
                  controller: phoneCtrl,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSpacing.s24),
                AppButton(
                  label: 'Save changes',
                  expand: true,
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty ||
                        !emailCtrl.text.contains('@')) {
                      setSheetState(
                        () => error = 'Enter a valid name and email address.',
                      );
                      return;
                    }
                    finance.updateProfile(
                      fullName: nameCtrl.text,
                      email: emailCtrl.text,
                      phone: phoneCtrl.text,
                    );
                    Navigator.of(sheetContext).pop();
                    showAppToast(
                      context,
                      message: 'Profile updated',
                      type: AppToastType.success,
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
