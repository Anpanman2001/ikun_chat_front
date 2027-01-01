import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import 'package:chatfront/core/router/app_routes.dart';
import 'package:chatfront/core/state/auth_controller.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_font_set.dart';
import 'package:chatfront/uikit/theme/app_icons.dart';
import 'package:chatfront/uikit/theme/app_spacing.dart';
import 'package:chatfront/uikit/theme/app_theme_controller.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_avatar.dart';
import 'package:chatfront/uikit/widgets/app_card.dart';
import '../controller/profile_settings_controller.dart';
import '../service/profile_settings_repository.dart';
import '../widget/profile_secondary_scaffold.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileSettingsController(
        themeController: context.read<AppThemeController>(),
        repository: ProfileSettingsRepository(
          authController: context.read<AuthController>(),
        ),
      )..initialize(),
      child: ProfileSettingsView(args: args),
    );
  }
}

class ProfileSettingsView extends StatelessWidget {
  const ProfileSettingsView({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ProfileSettingsController>();
    final darkMode = context.watch<AppThemeController>().darkMode;

    return ProfileSecondaryScaffold(
      title: l10n.profileSettings,
      args: args,
      showBottomBar: false,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                AppAvatar(
                  initial: args.userName.isEmpty ? 'I' : args.userName[0],
                  size: AppAvatarSize.large,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsAccountName,
                        style: context
                            .appTypography(AppFontSet.titleSmall)
                            .textStyle,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.settingsAccountId(
                          args.userId.isEmpty ? '882310' : args.userId,
                        ),
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textSecondary,
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  AppIcons.chevronRight,
                  color: context.appColor(AppColorSet.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(label: l10n.settingsPreferences),
          _SettingsCard(
            children: [
              _SwitchRow(
                label: l10n.settingsDarkMode,
                value: darkMode
                    ? l10n.settingsDarkModeOn
                    : l10n.settingsDarkModeOff,
                onChanged: controller.setDarkMode,
                enabledValue: darkMode,
              ),
              _Divider(),
              _SwitchRow(
                label: l10n.settingsNotifications,
                value: controller.notificationsEnabled
                    ? l10n.settingsNotificationsOn
                    : l10n.settingsNotificationsOff,
                onChanged: controller.setNotifications,
                enabledValue: controller.notificationsEnabled,
              ),
              _Divider(),
              _ArrowRow(
                label: l10n.settingsLanguage,
                value: l10n.settingsLanguageValue,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(label: l10n.settingsAccountSecurity),
          _SettingsCard(
            children: [
              _ArrowRow(
                label: l10n.settingsAccountBinding,
                value: l10n.settingsAccountBindingValue,
              ),
              _Divider(),
              _ArrowRow(label: l10n.settingsPrivacy),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionLabel(label: l10n.settingsAbout),
          _SettingsCard(
            children: [
              _ArrowRow(label: l10n.settingsHelp),
              _Divider(),
              _ArrowRow(
                label: l10n.settingsAboutUs,
                value: l10n.settingsVersion,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          FButton(
            variant: FButtonVariant.destructive,
            onPress: controller.loggingOut
                ? null
                : () async {
                    await controller.logout();
                    if (!context.mounted) return;
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
                  },
            child: controller.loggingOut
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.settingsLogout),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        label,
        style: context
            .appTypography(AppFontSet.caption)
            .textStyle
            .copyWith(color: context.appColor(AppColorSet.textSecondary)),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: context.appColor(AppColorSet.divider),
    );
  }
}

class _ArrowRow extends StatelessWidget {
  const _ArrowRow({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      minLeadingWidth: 0,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value!,
              style: context
                  .appTypography(AppFontSet.caption)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textSecondary)),
            ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            AppIcons.chevronRight,
            size: AppSpacing.lg,
            color: context.appColor(AppColorSet.textTertiary),
          ),
        ],
      ),
      onTap: () =>
          showFToast(context: context, title: Text(l10n.settingsComingSoon)),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.enabledValue,
  });

  final String label;
  final String value;
  final ValueChanged<bool> onChanged;
  final bool enabledValue;

  @override
  Widget build(BuildContext context) {
    final active = context.appColor(AppColorSet.fillPrimary);
    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(
            value: enabledValue,
            onChanged: (next) => onChanged(next),
            activeThumbColor: active,
          ),
        ],
      ),
    );
  }
}
