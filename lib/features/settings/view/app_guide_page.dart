import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../model/guide_step_model.dart';
import '../widgets/guide/app_guide_step_card.dart';

/// Complete step-by-step setup and usage guide explaining how to configure
/// tokens, build requests, inspect responses, and reuse history in API Pocket.
class AppGuidePage extends StatelessWidget {
  const AppGuidePage({super.key});

  static const List<GuideStepModel> _steps = [
    GuideStepModel(
      stepNumber: 1,
      title: AppStrings.guideStep1Title,
      description: AppStrings.guideStep1Description,
      tip: AppStrings.guideStep1Tip,
      icon: EvaIcons.shieldOutline,
      actionLabel: AppStrings.guideStep1Action,
      routePath: AppRoutes.apiTokens,
    ),
    GuideStepModel(
      stepNumber: 2,
      title: AppStrings.guideStep2Title,
      description: AppStrings.guideStep2Description,
      tip: AppStrings.guideStep2Tip,
      icon: EvaIcons.plusCircleOutline,
      actionLabel: AppStrings.guideStep2Action,
      routePath: AppRoutes.requestBuilder,
    ),
    GuideStepModel(
      stepNumber: 3,
      title: AppStrings.guideStep3Title,
      description: AppStrings.guideStep3Description,
      tip: AppStrings.guideStep3Tip,
      icon: EvaIcons.globe2Outline,
    ),
    GuideStepModel(
      stepNumber: 4,
      title: AppStrings.guideStep4Title,
      description: AppStrings.guideStep4Description,
      tip: AppStrings.guideStep4Tip,
      icon: EvaIcons.code,
    ),
    GuideStepModel(
      stepNumber: 5,
      title: AppStrings.guideStep5Title,
      description: AppStrings.guideStep5Description,
      tip: AppStrings.guideStep5Tip,
      icon: EvaIcons.paperPlaneOutline,
    ),
    GuideStepModel(
      stepNumber: 6,
      title: AppStrings.guideStep6Title,
      description: AppStrings.guideStep6Description,
      tip: AppStrings.guideStep6Tip,
      icon: EvaIcons.clockOutline,
      actionLabel: AppStrings.guideStep6Action,
      routePath: AppRoutes.history,
      useGoNavigation: true,
    ),
  ];

  void _handleStepAction(BuildContext context, GuideStepModel step) {
    final route = step.routePath;
    if (route == null) return;
    if (step.useGoNavigation) {
      context.go(route);
      return;
    }
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.appGuidePageTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              AppStrings.appGuidePageSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.md,
            AppSizes.lg,
            AppSizes.xxl,
          ),
          children: [
            _GuideOverviewBanner(),
            const SizedBox(height: AppSizes.xl),
            for (var i = 0; i < _steps.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSizes.md),
              AppGuideStepCard(
                step: _steps[i],
                onActionTap: _steps[i].routePath == null
                    ? null
                    : () => _handleStepAction(context, _steps[i]),
              ),
            ],
            const SizedBox(height: AppSizes.xl),
            AppButton.filled(
              label: AppStrings.guideStep2Action,
              icon: EvaIcons.paperPlaneOutline,
              isExpanded: true,
              onPressed: () => context.push(AppRoutes.requestBuilder),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideOverviewBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer.withValues(alpha: 0.72),
            colorScheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.25),
          width: AppSizes.borderThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.homeAppIconBox,
                height: AppSizes.homeAppIconBox,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(
                  EvaIcons.layersOutline,
                  size: AppSizes.iconMd,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical: AppSizes.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    border: Border.all(
                      color: colorScheme.outlineVariant,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: Text(
                    AppStrings.appGuideBannerBadge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            AppStrings.appGuideBannerTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            AppStrings.appGuideBannerDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
