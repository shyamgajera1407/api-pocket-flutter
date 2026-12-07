import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Grey skeleton loading placeholders for the Settings screen.
class SettingsLoadingView extends StatelessWidget {
  const SettingsLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primaryShade = colorScheme.surfaceContainerHighest;
    final secondaryShade = colorScheme.outlineVariant.withValues(alpha: 0.55);

    return ListView(
      key: const ValueKey('settings_loading_skeleton'),
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        for (var section = 0; section < 3; section++) ...[
          if (section > 0) const SizedBox(height: AppSizes.xl),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.35,
            child: Container(
              height: AppSizes.md,
              decoration: BoxDecoration(
                color: secondaryShade,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: AppSizes.lg,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: primaryShade,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  FractionallySizedBox(
                    widthFactor: 0.65,
                    child: Container(
                      height: AppSizes.md,
                      decoration: BoxDecoration(
                        color: secondaryShade,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
