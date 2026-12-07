import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/settings_section.dart';
import '../common/settings_section_header.dart';
import '../common/settings_tile.dart';

/// Settings section presenting verified app version, build, and local-first
/// privacy details without invented links or developer metadata.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const dividerIndent = AppSizes.lg + AppSizes.homeAppIconBox + AppSizes.md;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(
          icon: SettingsSection.about.icon,
          title: SettingsSection.about.title,
        ),
        const SizedBox(height: AppSizes.md),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SettingsTile(
                icon: EvaIcons.activityOutline,
                title: AppStrings.appName,
                subtitle: AppStrings.appSubtitle,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical: AppSizes.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: Text(
                    'v${AppStrings.appVersionValue} (${AppStrings.appBuildNumber})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Divider(
                height: 1,
                indent: dividerIndent,
                color: colorScheme.outlineVariant,
              ),
              const SettingsTile(
                icon: EvaIcons.code,
                title: AppStrings.appOpenSourceLabel,
                subtitle: AppStrings.appOpenSourceDescription,
              ),
              Divider(
                height: 1,
                indent: dividerIndent,
                color: colorScheme.outlineVariant,
              ),
              const SettingsTile(
                icon: EvaIcons.shieldOutline,
                title: AppStrings.appPrivacyLabel,
                subtitle: AppStrings.appPrivacyDescription,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
