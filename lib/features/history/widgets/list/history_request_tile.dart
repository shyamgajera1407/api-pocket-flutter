import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/app_colors.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/shared/widgets/common/bottom_to_top_hover_card.dart';
import 'package:api_pocket/shared/widgets/common/method_chip.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum _HistoryTileAction { reuse, delete }

/// Compact History list card displaying method, URL, status, timestamp,
/// duration, and Reuse / Delete overflow actions.
class HistoryRequestTile extends StatelessWidget {
  const HistoryRequestTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDeleteTap,
  });

  final HistoryItem item;
  final VoidCallback onTap;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formattedTime = DateFormat.MMMd().add_Hm().format(item.createdAt);
    final requestName = item.request.name?.trim();
    final duration = item.response?.formattedDuration;

    return BottomToTopHoverEffect(
      accentColor: AppColors.methodColor(item.request.method, theme.brightness),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.md,
              AppSizes.md,
              AppSizes.xs,
              AppSizes.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MethodChip(method: item.request.method, compact: true),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (requestName != null && requestName.isNotEmpty) ...[
                        Text(
                          requestName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xxs),
                      ],
                      Text(
                        item.request.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.monospace(
                          theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            formattedTime,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (duration != null)
                            Text(
                              duration,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.xs),
                _HistoryStatusPill(item: item),
                PopupMenuButton<_HistoryTileAction>(
                  icon: const Icon(
                    EvaIcons.moreVerticalOutline,
                    size: AppSizes.iconMd,
                  ),
                  tooltip: AppStrings.moreActionsTooltip,
                  onSelected: (action) {
                    switch (action) {
                      case _HistoryTileAction.reuse:
                        onTap();
                      case _HistoryTileAction.delete:
                        onDeleteTap();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<_HistoryTileAction>(
                      value: _HistoryTileAction.reuse,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            EvaIcons.repeatOutline,
                            size: AppSizes.iconSm,
                          ),
                          const SizedBox(width: AppSizes.sm),
                          const Text(AppStrings.reuseRequest),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HistoryTileAction>(
                      value: _HistoryTileAction.delete,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            EvaIcons.trash2Outline,
                            size: AppSizes.iconSm,
                            color: colorScheme.error,
                          ),
                          const SizedBox(width: AppSizes.sm),
                          Text(
                            AppStrings.deleteRequest,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryStatusPill extends StatelessWidget {
  const _HistoryStatusPill({required this.item});

  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final response = item.response;

    final String label;
    final Color accent;
    if (response != null) {
      label = '${response.statusCode}';
      accent = AppColors.statusColor(response.statusCode, theme.brightness);
    } else if (item.hasError) {
      label = AppStrings.requestErrorBadge;
      accent = colorScheme.error;
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(
          color: accent.withValues(alpha: 0.4),
          width: AppSizes.borderThin,
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: accent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
