import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/bottom_to_top_hover_card.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Top summary banner on the Settings screen highlighting current theme mode
/// and secure API token protection status.
class SettingsOverviewCard extends StatelessWidget {
  const SettingsOverviewCard({
    super.key,
    required this.themeMode,
    required this.hasToken,
  });

  final ThemeMode themeMode;
  final bool hasToken;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (themeIcon, themeLabel) = switch (themeMode) {
      ThemeMode.dark => (EvaIcons.moonOutline, AppStrings.themeDark),
      ThemeMode.light => (EvaIcons.sunOutline, AppStrings.themeLight),
      ThemeMode.system => (EvaIcons.smartphoneOutline, AppStrings.themeSystem),
    };

    return BottomToTopHoverEffect(
      child: Card(
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSizes.homeAppIconBox + AppSizes.xs,
                    height: AppSizes.homeAppIconBox + AppSizes.xs,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Icon(
                      EvaIcons.activityOutline,
                      size: AppSizes.iconLg,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xxs),
                        Text(
                          AppStrings.settingsOverviewSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: [
                  _StatusChip(
                    icon: themeIcon,
                    label: themeLabel,
                    accent: colorScheme.primary,
                  ),
                  _StatusChip(
                    icon: hasToken
                        ? EvaIcons.shieldOutline
                        : EvaIcons.shieldOffOutline,
                    label: hasToken
                        ? AppStrings.tokenStatusProtected
                        : AppStrings.tokenStatusNone,
                    accent: hasToken
                        ? colorScheme.tertiary
                        : colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
          width: AppSizes.borderThin,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSm, color: accent),
          const SizedBox(width: AppSizes.xs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
