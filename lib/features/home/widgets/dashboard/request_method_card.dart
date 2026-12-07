import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/theme/app_colors.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/shared/widgets/common/bottom_to_top_hover_card.dart';
import 'package:api_pocket/shared/widgets/common/method_chip.dart';
import 'package:flutter/material.dart';

/// Compact HTTP method launch card that opens Request Builder preselected
/// with [method].
class RequestMethodCard extends StatelessWidget {
  const RequestMethodCard({
    super.key,
    required this.method,
    required this.subtitle,
    required this.onTap,
  });

  final HttpMethodType method;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = AppColors.methodColor(method, theme.brightness);

    return Semantics(
      button: true,
      label: '${method.label} $subtitle',
      child: BottomToTopHoverEffect(
        accentColor: accent,
        child: Material(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: InkWell(
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTapTarget,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical: AppSizes.md,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(
                  color: accent.withValues(alpha: 0.35),
                  width: AppSizes.borderThin,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MethodChip(method: method, compact: true),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
