import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../viewmodel/home_state.dart';
import 'empty_requests_view.dart';
import 'recent_request_tile.dart';

/// Recent Requests dashboard section handling skeleton loading, empty state,
/// error retry, and compact history tiles.
class RecentRequestsSection extends StatelessWidget {
  const RecentRequestsSection({
    super.key,
    required this.state,
    required this.onSeeAllTap,
    required this.onCreateFirstRequest,
    required this.onRetry,
    required this.onSelectItem,
  });

  final HomeState state;
  final VoidCallback onSeeAllTap;
  final VoidCallback onCreateFirstRequest;
  final VoidCallback onRetry;
  final ValueChanged<HistoryItem> onSelectItem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.recentRequestsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onSeeAllTap,
              child: const Text(AppStrings.seeAll),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _buildBody(context),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (state.isLoading) {
      return const _RecentRequestsSkeleton();
    }
    if (state.hasError) {
      return _RecentRequestsErrorCard(
        message: state.errorMessage ?? AppStrings.failedToLoadRecent,
        onRetry: onRetry,
      );
    }
    if (state.isEmpty || state.recentRequests.isEmpty) {
      return EmptyRequestsView(onCreateFirstRequest: onCreateFirstRequest);
    }

    return Column(
      key: const ValueKey('recent_requests_loaded'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < state.recentRequests.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSizes.sm),
          RecentRequestTile(
            item: state.recentRequests[i],
            onTap: () => onSelectItem(state.recentRequests[i]),
          ),
        ],
      ],
    );
  }
}

class _RecentRequestsSkeleton extends StatelessWidget {
  const _RecentRequestsSkeleton()
    : super(key: const ValueKey('recent_requests_skeleton'));

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseColor = colorScheme.surfaceContainerHighest;
    final secondaryColor = colorScheme.outlineVariant.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(3, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index < 2 ? AppSizes.sm : 0),
          child: Card(
            margin: EdgeInsets.zero,
            child: SizedBox(
              height: AppSizes.homeSkeletonHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: AppSizes.minTapTarget,
                      height: AppSizes.xl,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: AppSizes.md,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: baseColor,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusSm,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          FractionallySizedBox(
                            widthFactor: 0.45,
                            child: Container(
                              height: AppSizes.sm + AppSizes.xxs,
                              decoration: BoxDecoration(
                                color: secondaryColor,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusSm,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Container(
                      width: AppSizes.xl + AppSizes.md,
                      height: AppSizes.lg + AppSizes.xs,
                      decoration: BoxDecoration(
                        color: secondaryColor,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _RecentRequestsErrorCard extends StatelessWidget {
  const _RecentRequestsErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      key: const ValueKey('recent_requests_error'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              EvaIcons.alertTriangleOutline,
              size: AppSizes.iconLg,
              color: colorScheme.error,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            AppButton.outlined(
              label: AppStrings.retryRequest,
              icon: EvaIcons.refreshOutline,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
