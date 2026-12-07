import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:flutter/material.dart';

import '../../model/history_filter.dart';
import 'history_request_tile.dart';

/// Displays a date group label (`Today`, `Yesterday`, or date) and its tiles.
class HistoryDateGroupView extends StatelessWidget {
  const HistoryDateGroupView({
    super.key,
    required this.group,
    required this.onItemTap,
    required this.onDeleteItem,
  });

  final HistoryDateGroup group;
  final ValueChanged<HistoryItem> onItemTap;
  final ValueChanged<HistoryItem> onDeleteItem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.sm),
          child: Row(
            children: [
              Text(
                group.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm,
                  vertical: AppSizes.xxs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '${group.items.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (var i = 0; i < group.items.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSizes.sm),
          HistoryRequestTile(
            item: group.items[i],
            onTap: () => onItemTap(group.items[i]),
            onDeleteTap: () => onDeleteItem(group.items[i]),
          ),
        ],
      ],
    );
  }
}
