import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import '../../model/history_filter.dart';

/// Horizontal filter chip bar for All, GET, POST, PUT, and DELETE methods.
class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final HistoryMethodFilter selectedFilter;
  final ValueChanged<HistoryMethodFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      child: Row(
        children: [
          for (var i = 0; i < HistoryMethodFilter.values.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSizes.sm),
            _MethodFilterChip(
              filter: HistoryMethodFilter.values[i],
              isSelected: HistoryMethodFilter.values[i] == selectedFilter,
              accent: HistoryMethodFilter.values[i].methodType != null
                  ? AppColors.methodColor(
                      HistoryMethodFilter.values[i].methodType!,
                      theme.brightness,
                    )
                  : colorScheme.primary,
              onTap: () => onFilterSelected(HistoryMethodFilter.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _MethodFilterChip extends StatelessWidget {
  const _MethodFilterChip({
    required this.filter,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final HistoryMethodFilter filter;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: filter.label,
      child: Material(
        color: isSelected
            ? accent.withValues(alpha: 0.16)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              border: Border.all(
                color: isSelected ? accent : colorScheme.outlineVariant,
                width: isSelected ? 1.5 : AppSizes.borderThin,
              ),
            ),
            child: Text(
              filter.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected ? accent : colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
