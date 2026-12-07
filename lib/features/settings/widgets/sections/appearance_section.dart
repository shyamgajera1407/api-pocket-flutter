import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/settings_section.dart';
import '../common/settings_section_header.dart';
import '../common/settings_tile.dart';

/// Settings section managing Light and Dark Mode using a Switch control.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({
    super.key,
    required this.selectedMode,
    required this.isBusy,
    required this.onDarkModeChanged,
  });

  final ThemeMode selectedMode;
  final bool isBusy;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  Widget build(BuildContext context) {
    final isDarkActive = selectedMode == ThemeMode.dark;
    final activeLabel = isDarkActive
        ? AppStrings.themeDark
        : AppStrings.themeLight;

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
          child: SettingsTile(
            icon: isDarkActive ? EvaIcons.moonOutline : EvaIcons.sunOutline,
            title: AppStrings.darkModeTitle,
            subtitle: AppStrings.darkModeSubtitle,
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
        ),
      ],
    );
  }
}
