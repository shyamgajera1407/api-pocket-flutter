import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/theme/app_colors.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:flutter/material.dart';

/// Color-coded badge displaying an HTTP verb (GET/POST/PUT/DELETE).
class MethodChip extends StatelessWidget {
  const MethodChip({super.key, required this.method, this.compact = false});

  final HttpMethodType method;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppColors.methodColor(method, theme.brightness);
    final textStyle =
        (compact ? theme.textTheme.labelSmall : theme.textTheme.labelMedium)
            ?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSizes.sm : AppSizes.md,
        vertical: compact ? AppSizes.xs : AppSizes.sm - AppSizes.xxs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(
          color: accent.withValues(alpha: 0.45),
          width: AppSizes.borderThin,
        ),
      ),
      child: Text(method.label, style: textStyle),
    );
  }
}
