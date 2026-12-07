import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/shared/widgets/common/bottom_to_top_hover_card.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Reusable Settings row tile with leading icon badge, title, optional
/// subtitle, trailing control or chevron, and bottom-to-top long-press/hover
/// highlight.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isDestructive = false,
    this.showChevron = false,
    this.enableHoverEffect = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDestructive;
  final bool showChevron;
  final bool enableHoverEffect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = isDestructive ? colorScheme.error : colorScheme.primary;
    final iconBg = isDestructive
        ? colorScheme.errorContainer.withValues(alpha: 0.45)
        : colorScheme.primaryContainer.withValues(alpha: 0.65);

    return BottomToTopHoverEffect(
      enabled: enableHoverEffect,
      enableLift: false,
      borderRadius: BorderRadius.zero,
      accentColor: accent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg,
              vertical: AppSizes.md,
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.homeAppIconBox,
                  height: AppSizes.homeAppIconBox,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: Icon(icon, size: AppSizes.iconMd, color: accent),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDestructive
                              ? colorScheme.error
                              : colorScheme.onSurface,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.xxs),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSizes.sm),
                  trailing!,
                ] else if (showChevron && onTap != null) ...[
                  const SizedBox(width: AppSizes.sm),
                  Icon(
                    EvaIcons.chevronRightOutline,
                    size: AppSizes.iconSm,
                    color: isDestructive
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
