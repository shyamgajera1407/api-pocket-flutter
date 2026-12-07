import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/bottom_to_top_hover_card.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Card displaying a single saved [ApiTokenModel] with reveal toggle, copy,
/// set-active, edit, and delete actions.
class ApiTokenListCard extends StatefulWidget {
  const ApiTokenListCard({
    super.key,
    required this.token,
    required this.isBusy,
    required this.onCopy,
    required this.onSetActive,
    required this.onEdit,
    required this.onDelete,
  });

  final ApiTokenModel token;
  final bool isBusy;
  final VoidCallback onCopy;
  final VoidCallback onSetActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<ApiTokenListCard> createState() => _ApiTokenListCardState();
}

class _ApiTokenListCardState extends State<ApiTokenListCard> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final token = widget.token;
    final accent = token.isActive ? colorScheme.tertiary : colorScheme.primary;
    final formattedDate = DateFormat.yMMMd().format(token.createdAt);

    return BottomToTopHoverEffect(
      accentColor: accent,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: AppSizes.homeAppIconBox,
                    height: AppSizes.homeAppIconBox,
                    decoration: BoxDecoration(
                      color: token.isActive
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Icon(
                      token.isActive
                          ? EvaIcons.shieldOutline
                          : EvaIcons.lockOutline,
                      size: AppSizes.iconMd,
                      color: token.isActive
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                token.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (token.isActive) ...[
                              const SizedBox(width: AppSizes.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.sm,
                                  vertical: AppSizes.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.tertiary.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusFull,
                                  ),
                                  border: Border.all(
                                    color: colorScheme.tertiary.withValues(
                                      alpha: 0.4,
                                    ),
                                    width: AppSizes.borderThin,
                                  ),
                                ),
                                child: Text(
                                  AppStrings.activeTokenBadge,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.tertiary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSizes.xxs),
                        Text(
                          formattedDate,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.md,
                  AppSizes.xs,
                  AppSizes.xs,
                  AppSizes.xs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                    width: AppSizes.borderThin,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _revealed ? token.token : token.maskedPreview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.monospace(
                          theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    AppButton.icon(
                      icon: _revealed
                          ? EvaIcons.eyeOffOutline
                          : EvaIcons.eyeOutline,
                      tooltip: _revealed
                          ? AppStrings.hideTokenTooltip
                          : AppStrings.showTokenTooltip,
                      onPressed: () {
                        setState(() {
                          _revealed = !_revealed;
                        });
                      },
                    ),
                    AppButton.icon(
                      icon: EvaIcons.copyOutline,
                      tooltip: AppStrings.copyTokenTooltip,
                      onPressed: widget.onCopy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: [
                  if (!token.isActive)
                    AppButton.filled(
                      label: AppStrings.setActiveTokenAction,
                      icon: EvaIcons.checkmarkCircle2Outline,
                      onPressed: widget.isBusy ? null : widget.onSetActive,
                    ),
                  AppButton.outlined(
                    label: AppStrings.editTokenTooltip,
                    icon: EvaIcons.edit2Outline,
                    onPressed: widget.isBusy ? null : widget.onEdit,
                  ),
                  AppButton.outlined(
                    label: AppStrings.deleteRequest,
                    icon: EvaIcons.trash2Outline,
                    foregroundColor: colorScheme.error,
                    onPressed: widget.isBusy ? null : widget.onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
