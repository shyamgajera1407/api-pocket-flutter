import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/bottom_to_top_hover_card.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import '../../model/guide_step_model.dart';

/// Card displaying a numbered setup and usage instruction step with an
/// optional quick navigation button.
class AppGuideStepCard extends StatelessWidget {
  const AppGuideStepCard({super.key, required this.step, this.onActionTap});

  final GuideStepModel step;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BottomToTopHoverEffect(
      accentColor: colorScheme.primary,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSizes.homeAppIconBox,
                    height: AppSizes.homeAppIconBox,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(
                        alpha: 0.72,
                      ),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Icon(
                      step.icon,
                      size: AppSizes.iconMd,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.sm,
                            vertical: AppSizes.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull,
                            ),
                          ),
                          child: Text(
                            '${AppStrings.appGuideStepPrefix} ${step.stepNumber}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          step.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              Text(
                step.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                    width: AppSizes.borderThin,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      EvaIcons.flashOutline,
                      size: AppSizes.iconSm,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Text(
                        '${AppStrings.appGuideTipLabel}: ${step.tip}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (step.actionLabel != null && onActionTap != null) ...[
                const SizedBox(height: AppSizes.md),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton.outlined(
                    label: step.actionLabel!,
                    icon: EvaIcons.arrowForwardOutline,
                    onPressed: onActionTap,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
