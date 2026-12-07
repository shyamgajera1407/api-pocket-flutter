import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Top bar for the History screen displaying title, subtitle, and Clear History
/// action.
class HistoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HistoryAppBar({
    super.key,
    required this.canClearAll,
    required this.onClearAllTap,
  });

  final bool canClearAll;
  final VoidCallback onClearAllTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canPopLocal = ModalRoute.of(context)?.canPop ?? false;
    final canPopRoot = Navigator.of(context, rootNavigator: true).canPop();
    final showRootBack = !canPopLocal && canPopRoot;

    return AppBar(
      leading: showRootBack ? BackButton(onPressed: () => context.pop()) : null,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.historyTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppStrings.historySubtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        AppButton.icon(
          icon: EvaIcons.trash2Outline,
          tooltip: AppStrings.clearHistoryTooltip,
          foregroundColor: canClearAll ? colorScheme.error : null,
          onPressed: canClearAll ? onClearAllTap : null,
        ),
        const SizedBox(width: AppSizes.xs),
      ],
    );
  }
}
