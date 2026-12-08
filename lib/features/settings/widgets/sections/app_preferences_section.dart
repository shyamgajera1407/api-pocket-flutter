import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/settings_section.dart';
import '../common/settings_section_header.dart';
import '../common/settings_tile.dart';

/// Settings section exposing privacy, request timeout, history clearing, and
/// preference reset actions.
class AppPreferencesSection extends StatelessWidget {
  const AppPreferencesSection({
    super.key,
    required this.maskTokenInHistory,
    this.requestTimeoutSeconds = 30,
    required this.isBusy,
    required this.onMaskTokenInHistoryChanged,
    this.onRequestTimeoutChanged,
    required this.onClearHistoryTap,
    required this.onResetPreferencesTap,
  });

  static const List<int> _timeoutOptions = [10, 30, 60, 120];

  final bool maskTokenInHistory;
  final int requestTimeoutSeconds;
  final bool isBusy;
  final ValueChanged<bool> onMaskTokenInHistoryChanged;
  final ValueChanged<int>? onRequestTimeoutChanged;
  final VoidCallback onClearHistoryTap;
  final VoidCallback onResetPreferencesTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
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
              if (onRequestTimeoutChanged != null) ...[
                Divider(
                  height: 1,
                  indent: dividerIndent,
                  color: colorScheme.outlineVariant,
                ),
                SettingsTile(
                  icon: EvaIcons.clockOutline,
                  title: AppStrings.requestTimeoutTitle,
                  subtitle: AppStrings.requestTimeoutSubtitle,
                  trailing: PopupMenuButton<int>(
                    key: const ValueKey('preferences_timeout_selector'),
                    enabled: !isBusy,
                    initialValue: requestTimeoutSeconds,
                    tooltip: AppStrings.requestTimeoutTitle,
                    onSelected: onRequestTimeoutChanged,
                    itemBuilder: (context) => [
                      for (final seconds in _timeoutOptions)
                        PopupMenuItem<int>(
                          value: seconds,
                          child: Text(
                            '$seconds${AppStrings.timeoutSecondsSuffix}',
                          ),
                        ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.md,
                        vertical: AppSizes.xs + AppSizes.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$requestTimeoutSeconds${AppStrings.timeoutSecondsSuffix}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppSizes.xs),
                          Icon(
                            EvaIcons.chevronDownOutline,
                            size: AppSizes.iconSm,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
