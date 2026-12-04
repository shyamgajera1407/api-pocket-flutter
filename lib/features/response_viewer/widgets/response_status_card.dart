import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/theme/app_colors.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Displays the HTTP status code badge, status message, duration, and size.
class ResponseStatusCard extends StatelessWidget {
  const ResponseStatusCard({super.key, required this.response});

  final ResponseModel response;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = AppColors.statusColor(response.statusCode, theme.brightness);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Wrap(
          spacing: AppSizes.md,
          runSpacing: AppSizes.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md,
                    vertical: AppSizes.xs + AppSizes.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.45),
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: Text(
                    '${response.statusCode}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        response.statusMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        response.statusCategory,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: AppSizes.md,
              runSpacing: AppSizes.xs,
              children: [
                _MetricPill(
                  icon: EvaIcons.clockOutline,
                  label: response.formattedDuration,
                ),
                _MetricPill(
                  icon: EvaIcons.fileTextOutline,
                  label: response.formattedSize,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconSm, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSizes.xs),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
