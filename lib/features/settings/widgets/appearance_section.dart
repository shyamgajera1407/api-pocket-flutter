import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../model/settings_section.dart';
import 'settings_section_header.dart';
import 'settings_tile.dart';

/// Settings section managing Dark Mode and System Theme synchronization using
/// dedicated Switch controls.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({
    super.key,
    required this.selectedMode,
    required this.isBusy,
    required this.onDarkModeChanged,
    required this.onFollowSystemThemeChanged,
  });

  final ThemeMode selectedMode;
  final bool isBusy;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<bool> onFollowSystemThemeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final followSystem = selectedMode == ThemeMode.system;
    final isDarkActive = followSystem
        ? theme.brightness == Brightness.dark
        : selectedMode == ThemeMode.dark;

    final activeLabel = switch (selectedMode) {
      ThemeMode.light => AppStrings.themeLight,
      ThemeMode.dark => AppStrings.themeDark,
      ThemeMode.system => AppStrings.themeSystem,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(
          icon: SettingsSection.appearance.icon,
          title: SettingsSection.appearance.title,
          trailingBadge: activeLabel,
        ),
        const SizedBox(height: AppSizes.md),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SettingsTile(
                icon: isDarkActive ? EvaIcons.moonOutline : EvaIcons.sunOutline,
                title: AppStrings.darkModeTitle,
                subtitle: followSystem
                    ? AppStrings.darkModeFollowingSystemSubtitle
                    : AppStrings.darkModeSubtitle,
                trailing: Switch(
                  key: const ValueKey('appearance_dark_mode_switch'),
                  value: isDarkActive,
                  thumbIcon: WidgetStateProperty.resolveWith((states) {
                    return Icon(
                      states.contains(WidgetState.selected)
                          ? EvaIcons.moon
                          : EvaIcons.sunOutline,
                      size: AppSizes.iconSm,
                    );
                  }),
                  onChanged: isBusy ? null : onDarkModeChanged,
                ),
                onTap: isBusy ? null : () => onDarkModeChanged(!isDarkActive),
              ),
              Divider(
                height: 1,
                indent: AppSizes.lg + AppSizes.homeAppIconBox + AppSizes.md,
                color: colorScheme.outlineVariant,
              ),
              SettingsTile(
                icon: EvaIcons.smartphoneOutline,
                title: AppStrings.followSystemThemeTitle,
                subtitle: AppStrings.followSystemThemeSubtitle,
                trailing: Switch(
                  key: const ValueKey('appearance_system_theme_switch'),
                  value: followSystem,
                  onChanged: isBusy ? null : onFollowSystemThemeChanged,
                ),
                onTap: isBusy
                    ? null
                    : () => onFollowSystemThemeChanged(!followSystem),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
