import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/shared/widgets/app_button.dart';
import 'package:api_pocket/shared/widgets/bottom_to_top_hover_card.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../model/settings_section.dart';
import 'settings_section_header.dart';
import 'settings_tile.dart';

/// Settings section displaying active API token status, quick add/remove
/// controls, and an entry point to view all saved tokens.
class ApiTokenSection extends StatelessWidget {
  const ApiTokenSection({
    super.key,
    required this.hasToken,
    required this.tokenCount,
    this.activeTokenTitle,
    required this.isBusy,
    required this.onAddToken,
    required this.onViewAllTokens,
    required this.onRemoveToken,
  });

  final bool hasToken;
  final int tokenCount;
  final String? activeTokenTitle;
  final bool isBusy;
  final VoidCallback onAddToken;
  final VoidCallback onViewAllTokens;
  final VoidCallback onRemoveToken;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasActiveTitle =
        activeTokenTitle != null && activeTokenTitle!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(
          icon: SettingsSection.apiAuthentication.icon,
          title: SettingsSection.apiAuthentication.title,
          trailingBadge: hasToken
              ? AppStrings.configuredBadge
              : AppStrings.notConfiguredBadge,
          badgeColor: hasToken
              ? colorScheme.tertiary
              : colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: AppSizes.md),
        BottomToTopHoverEffect(
          accentColor: hasToken ? colorScheme.tertiary : colorScheme.primary,
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: AppSizes.homeAppIconBox,
                            height: AppSizes.homeAppIconBox,
                            decoration: BoxDecoration(
                              color: hasToken
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMd,
                              ),
                            ),
                            child: Icon(
                              hasToken
                                  ? EvaIcons.shieldOutline
                                  : EvaIcons.shieldOffOutline,
                              size: AppSizes.iconMd,
                              color: hasToken
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasActiveTitle
                                      ? activeTokenTitle!
                                      : AppStrings.apiTokenTitle,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSizes.xxs),
                                Text(
                                  hasToken
                                      ? AppStrings.tokenConfiguredStatus
                                      : AppStrings.tokenNotConfiguredStatus,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: hasToken
                                        ? colorScheme.primary
                                        : colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (hasToken) ...[
                        const SizedBox(height: AppSizes.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md,
                            vertical: AppSizes.sm,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusSm,
                            ),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                              width: AppSizes.borderThin,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                EvaIcons.lockOutline,
                                size: AppSizes.iconSm,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSizes.sm),
                              Expanded(
                                child: Text(
                                  AppStrings.maskedTokenPreview,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.monospace(
                                    theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSizes.md),
                      Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.sm,
                        children: [
                          AppButton.filled(
                            label: AppStrings.addTokenAction,
                            icon: EvaIcons.plusCircleOutline,
                            onPressed: isBusy ? null : onAddToken,
                          ),
                          if (hasToken)
                            AppButton.outlined(
                              label: AppStrings.removeTokenAction,
                              icon: EvaIcons.trash2Outline,
                              foregroundColor: colorScheme.error,
                              onPressed: isBusy ? null : onRemoveToken,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: colorScheme.outlineVariant),
                SettingsTile(
                  icon: EvaIcons.layersOutline,
                  title: AppStrings.viewAllTokensAction,
                  subtitle: AppStrings.viewAllTokensSubtitle,
                  enableHoverEffect: false,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tokenCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.sm,
                            vertical: AppSizes.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull,
                            ),
                          ),
                          child: Text(
                            '$tokenCount',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const SizedBox(width: AppSizes.xs),
                      Icon(
                        EvaIcons.chevronRightOutline,
                        size: AppSizes.iconSm,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  onTap: isBusy ? null : onViewAllTokens,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
