import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Empty state shown when no recent requests have been recorded yet.
class EmptyRequestsView extends StatelessWidget {
  const EmptyRequestsView({super.key, required this.onCreateFirstRequest});

  final VoidCallback onCreateFirstRequest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              EvaIcons.inboxOutline,
              size: AppSizes.emptyStateIconSize,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              AppStrings.noRequestsYet,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              AppStrings.noRequestsSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            AppButton.filled(
              label: AppStrings.createFirstRequest,
              icon: EvaIcons.plusCircleOutline,
              onPressed: onCreateFirstRequest,
            ),
          ],
        ),
      ),
    );
  }
}
