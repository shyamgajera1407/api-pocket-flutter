import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Grey skeleton-style loading placeholders for the History screen.
class HistoryLoadingView extends StatelessWidget {
  const HistoryLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primaryShade = colorScheme.surfaceContainerHighest;
    final secondaryShade = colorScheme.outlineVariant.withValues(alpha: 0.55);

    return ListView(
      key: const ValueKey('history_loading_skeleton'),
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.3,
          child: Container(
            height: AppSizes.md,
            decoration: BoxDecoration(
              color: secondaryShade,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.md),
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(height: AppSizes.sm),
          Card(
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
                        color: primaryShade,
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
                              color: primaryShade,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusSm,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          FractionallySizedBox(
                            widthFactor: 0.5,
                            child: Container(
                              height: AppSizes.sm + AppSizes.xxs,
                              decoration: BoxDecoration(
                                color: secondaryShade,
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
                        color: secondaryShade,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
