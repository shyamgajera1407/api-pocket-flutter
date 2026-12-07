import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/settings_section.dart';
import '../common/settings_section_header.dart';
import '../common/settings_tile.dart';

/// Settings section exposing privacy, history clearing, and preference reset
/// actions.
class AppPreferencesSection extends StatelessWidget {
  const AppPreferencesSection({
    super.key,
    required this.maskTokenInHistory,
    required this.isBusy,
    required this.onMaskTokenInHistoryChanged,
    required this.onClearHistoryTap,
    required this.onResetPreferencesTap,
  });

  final bool maskTokenInHistory;
  final bool isBusy;
  final ValueChanged<bool> onMaskTokenInHistoryChanged;
  final VoidCallback onClearHistoryTap;
  final VoidCallback onResetPreferencesTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const dividerIndent = AppSizes.lg + AppSizes.homeAppIconBox + AppSizes.md;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(
          icon: SettingsSection.appPreferences.icon,
          title: SettingsSection.appPreferences.title,
        ),
        const SizedBox(height: AppSizes.md),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SettingsTile(
                icon: EvaIcons.eyeOffOutline,
                title: AppStrings.maskTokenHistoryTitle,
                subtitle: AppStrings.maskTokenHistorySubtitle,
                trailing: Switch(
                  key: const ValueKey('preferences_mask_token_switch'),
                  value: maskTokenInHistory,
                  onChanged: isBusy ? null : onMaskTokenInHistoryChanged,
                ),
                onTap: isBusy
                    ? null
                    : () => onMaskTokenInHistoryChanged(!maskTokenInHistory),
              ),
              Divider(
                height: 1,
                indent: dividerIndent,
                color: colorScheme.outlineVariant,
              ),
              SettingsTile(
                icon: EvaIcons.trash2Outline,
                title: AppStrings.clearRequestHistoryTitle,
                subtitle: AppStrings.clearRequestHistorySubtitle,
                isDestructive: true,
                showChevron: true,
                onTap: isBusy ? null : onClearHistoryTap,
              ),
              Divider(
                height: 1,
                indent: dividerIndent,
                color: colorScheme.outlineVariant,
              ),
              SettingsTile(
                icon: EvaIcons.refreshOutline,
                title: AppStrings.resetPreferencesTitle,
                subtitle: AppStrings.resetPreferencesSubtitle,
                showChevron: true,
                onTap: isBusy ? null : onResetPreferencesTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
