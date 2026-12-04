import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Top bar for the Home dashboard displaying the API Pocket brand mark and
/// Settings shortcut.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key, required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      titleSpacing: AppSizes.lg,
      title: Row(
        children: [
          Container(
            width: AppSizes.homeAppIconBox,
            height: AppSizes.homeAppIconBox,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.25),
                width: AppSizes.borderThin,
              ),
            ),
            child: Icon(
              EvaIcons.activityOutline,
              size: AppSizes.iconMd,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  AppStrings.appSubtitle,
                  maxLines: 1,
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
      actions: [
        AppButton.icon(
          icon: EvaIcons.settingsOutline,
          tooltip: AppStrings.settingsTitle,
          onPressed: onSettingsTap,
        ),
        const SizedBox(width: AppSizes.xs),
      ],
    );
  }
}
