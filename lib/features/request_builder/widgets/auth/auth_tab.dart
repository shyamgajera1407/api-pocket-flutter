import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Auth tab allowing optional Bearer token attachment from secure storage.
class AuthTab extends StatelessWidget {
  const AuthTab({
    super.key,
    required this.attachAuthToken,
    required this.hasToken,
    this.hasManualAuthHeader = false,
    required this.onToggleAttachToken,
    required this.onOpenSettings,
  });

  final bool attachAuthToken;
  final bool hasToken;
  final bool hasManualAuthHeader;
  final ValueChanged<bool> onToggleAttachToken;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Card(
          child: SwitchListTile(
            value: attachAuthToken,
            onChanged: onToggleAttachToken,
            title: const Text(AppStrings.attachTokenTitle),
            subtitle: const Text(AppStrings.attachTokenSubtitle),
            secondary: Icon(
              hasToken ? EvaIcons.shieldOutline : EvaIcons.shieldOffOutline,
              size: AppSizes.iconLg,
              color: hasToken
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (attachAuthToken && hasManualAuthHeader) ...[
          const SizedBox(height: AppSizes.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    EvaIcons.infoOutline,
                    size: AppSizes.iconMd,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Text(
                      AppStrings.manualAuthOverrideInfo,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSizes.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      hasToken
                          ? EvaIcons.checkmarkCircle2Outline
                          : EvaIcons.alertCircleOutline,
                      size: AppSizes.iconMd,
                      color: hasToken
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Text(
                        hasToken
                            ? AppStrings.tokenAvailableInfo
                            : AppStrings.noTokenSavedInfo,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                if (!hasToken) ...[
                  const SizedBox(height: AppSizes.md),
                  AppButton.outlined(
                    label: AppStrings.openSettings,
                    icon: EvaIcons.settingsOutline,
                    onPressed: onOpenSettings,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
