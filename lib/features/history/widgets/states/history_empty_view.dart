import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Empty state widget for both an empty history store and empty search/filter
/// results.
class HistoryEmptyView extends StatelessWidget {
  const HistoryEmptyView({
    super.key,
    required this.isFilteredEmpty,
    this.onCreateNewRequest,
    this.onClearFilters,
  });

  final bool isFilteredEmpty;
  final VoidCallback? onCreateNewRequest;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFilteredEmpty ? EvaIcons.searchOutline : EvaIcons.clockOutline,
              size: AppSizes.emptyStateIconSize,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              isFilteredEmpty
                  ? AppStrings.noMatchingHistoryTitle
                  : AppStrings.noHistoryYetTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              isFilteredEmpty
                  ? AppStrings.noMatchingHistoryDescription
                  : AppStrings.noHistoryYetDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            if (isFilteredEmpty && onClearFilters != null)
              AppButton.outlined(
                label: AppStrings.clearFilters,
                icon: EvaIcons.closeCircleOutline,
                onPressed: onClearFilters,
              )
            else if (!isFilteredEmpty && onCreateNewRequest != null)
              AppButton.filled(
                label: AppStrings.createNewRequest,
                icon: EvaIcons.plusCircleOutline,
                onPressed: onCreateNewRequest,
              ),
          ],
        ),
      ),
    );
  }
}
