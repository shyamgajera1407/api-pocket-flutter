import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/theme/app_colors.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:flutter/material.dart';

/// Equal-width selectable chip row for choosing the HTTP request method.
class MethodSelector extends StatelessWidget {
  const MethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onChanged,
  });

  final HttpMethodType selectedMethod;
  final ValueChanged<HttpMethodType> onChanged;

  @override
  Widget build(BuildContext context) {
    final methods = HttpMethodType.values;

    return Row(
      children: [
        for (var i = 0; i < methods.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSizes.sm),
          Expanded(
            child: _SelectableMethodChip(
              method: methods[i],
              isSelected: methods[i] == selectedMethod,
              onTap: () => onChanged(methods[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectableMethodChip extends StatelessWidget {
  const _SelectableMethodChip({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final HttpMethodType method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = AppColors.methodColor(method, theme.brightness);

    final backgroundColor = isSelected
        ? accent.withValues(alpha: 0.16)
        : colorScheme.surface;
    final borderColor = isSelected ? accent : colorScheme.outlineVariant;
    final textColor = isSelected ? accent : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: method.label,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : AppSizes.borderThin,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                method.label,
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
