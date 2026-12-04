import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:flutter/material.dart';

/// Top bar for the Settings screen displaying title and subtitle.
class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SettingsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.settingsTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppStrings.settingsSubtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      // actions: [
      //   Padding(
      //     padding: const EdgeInsets.only(right: AppSizes.md),
      //     child: Icon(
      //       EvaIcons.settingsOutline,
      //       size: AppSizes.iconMd,
      //       color: colorScheme.onSurfaceVariant,
      //     ),
      //   ),
      // ],
    );
  }
}
