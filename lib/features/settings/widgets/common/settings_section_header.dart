import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Polished section header with tinted icon badge, label, and optional
/// trailing status badge.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailingBadge,
    this.badgeColor,
  });

  final IconData icon;
  final String title;
  final String? trailingBadge;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final resolvedBadgeColor = badgeColor ?? colorScheme.primary;

    return Row(
      children: [
        Container(
          width: AppSizes.iconLg + AppSizes.xs,
          height: AppSizes.iconLg + AppSizes.xs,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          ),
          child: Icon(icon, size: AppSizes.iconSm, color: colorScheme.primary),
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
            ),
          ),
        ),
        if (trailingBadge != null && trailingBadge!.isNotEmpty) ...[
          const SizedBox(width: AppSizes.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.sm,
              vertical: AppSizes.xs,
            ),
            decoration: BoxDecoration(
              color: resolvedBadgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              border: Border.all(
                color: resolvedBadgeColor.withValues(alpha: 0.35),
                width: AppSizes.borderThin,
              ),
            ),
            child: Text(
              trailingBadge!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: resolvedBadgeColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
