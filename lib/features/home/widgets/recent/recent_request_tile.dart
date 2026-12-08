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

/// Compact tile displaying a recent [HistoryItem] with method, URL, status,
/// and timestamp.
class RecentRequestTile extends StatelessWidget {
  const RecentRequestTile({super.key, required this.item, required this.onTap});

  final HistoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formattedDate = _formatTimestamp(item.createdAt);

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
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical: AppSizes.md,
              ),
              child: Row(
                children: [
                  MethodChip(method: item.request.method, compact: true),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                        Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  _StatusBadge(item: item),
                  const SizedBox(width: AppSizes.xs),
                  Icon(
                    EvaIcons.chevronRightOutline,
                    size: AppSizes.iconSm,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (!diff.isNegative) {
      if (diff.inMinutes < 1) {
        return AppStrings.justNow;
      }
      if (diff.inMinutes < 60) {
        return '${diff.inMinutes}${AppStrings.minutesAgoSuffix}';
      }
      if (diff.inHours < 24) {
        return '${diff.inHours}${AppStrings.hoursAgoSuffix}';
      }
    }
    return DateFormat.MMMd().add_Hm().format(timestamp);
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.item});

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
