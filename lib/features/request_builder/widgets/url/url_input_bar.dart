import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/app_text_field.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import 'method_selector.dart';

/// Modern request composer card with selectable HTTP method chips, full-width
/// URL input, and prominent Send Request action button.
class UrlInputBar extends StatelessWidget {
  const UrlInputBar({
    super.key,
    required this.method,
    required this.url,
    required this.urlError,
    required this.onMethodChanged,
    required this.onUrlChanged,
    required this.onSend,
    this.enabledHeaderCount = 0,
    this.attachAuthToken = false,
    this.onHeadersChipTap,
    this.onAuthChipTap,
  });

  final HttpMethodType method;
  final String url;
  final String? urlError;
  final ValueChanged<HttpMethodType> onMethodChanged;
  final ValueChanged<String> onUrlChanged;
  final VoidCallback onSend;
  final int enabledHeaderCount;
  final bool attachAuthToken;
  final VoidCallback? onHeadersChipTap;
  final VoidCallback? onAuthChipTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MethodSelector(selectedMethod: method, onChanged: onMethodChanged),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            value: url,
            hint: AppStrings.urlHint,
            errorText: urlError,
            prefixIcon: EvaIcons.globe2Outline,
            monospace: true,
            showClearButton: true,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.send,
            onChanged: onUrlChanged,
            onSubmitted: (_) => onSend(),
          ),
          const SizedBox(height: AppSizes.md),
          AppButton.filled(
            label: AppStrings.sendRequest,
            icon: EvaIcons.paperPlaneOutline,
            tooltip: AppStrings.sendRequestTooltip,
            isExpanded: true,
            onPressed: onSend,
          ),
          if (enabledHeaderCount > 0 || attachAuthToken) ...[
            const SizedBox(height: AppSizes.sm),
            Wrap(
              spacing: AppSizes.sm,
              runSpacing: AppSizes.xs,
              children: [
                if (enabledHeaderCount > 0)
                  _ComposerBadge(
                    icon: EvaIcons.listOutline,
                    label: '${AppStrings.headersTab} ($enabledHeaderCount)',
                    onTap: onHeadersChipTap,
                  ),
                if (attachAuthToken)
                  _ComposerBadge(
                    icon: EvaIcons.shieldOutline,
                    label: AppStrings.authEnabledBadge,
                    highlighted: true,
                    onTap: onAuthChipTap,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ComposerBadge extends StatelessWidget {
  const _ComposerBadge({
    required this.icon,
    required this.label,
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bgColor = highlighted
        ? colorScheme.primaryContainer
        : colorScheme.surface;
    final fgColor = highlighted
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm,
            vertical: AppSizes.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            border: Border.all(
              color: highlighted
                  ? colorScheme.primary.withValues(alpha: 0.35)
                  : colorScheme.outlineVariant,
              width: AppSizes.borderThin,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSizes.iconSm, color: fgColor),
              const SizedBox(width: AppSizes.xs),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
