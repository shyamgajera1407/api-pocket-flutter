import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Friendly error and cancellation display with retry and copy-details actions.
class ResponseErrorView extends StatelessWidget {
  const ResponseErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.failureType,
  });

  final String message;
  final VoidCallback onRetry;
  final ApiFailureType? failureType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isCancelled = failureType == ApiFailureType.cancelled;
    final iconColor = isCancelled
        ? colorScheme.onSurfaceVariant
        : colorScheme.error;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_resolveIcon(), size: AppSizes.xxl, color: iconColor),
                const SizedBox(height: AppSizes.md),
                Text(
                  isCancelled
                      ? AppStrings.cancelledTitle
                      : AppStrings.errorTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                Wrap(
                  spacing: AppSizes.sm,
                  runSpacing: AppSizes.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    AppButton.filled(
                      label: AppStrings.retryRequest,
                      icon: EvaIcons.refreshOutline,
                      onPressed: onRetry,
                    ),
                    AppButton.outlined(
                      label: AppStrings.copyErrorDetails,
                      icon: EvaIcons.copyOutline,
                      onPressed: () => _copyError(context),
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

  IconData _resolveIcon() {
    return switch (failureType) {
      ApiFailureType.noInternet => EvaIcons.wifiOffOutline,
      ApiFailureType.timeout => EvaIcons.clockOutline,
      ApiFailureType.sslError => EvaIcons.shieldOffOutline,
      ApiFailureType.cancelled => EvaIcons.slashOutline,
      ApiFailureType.invalidUrl ||
      ApiFailureType.unknown ||
      null => EvaIcons.alertTriangleOutline,
    };
  }

  Future<void> _copyError(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }
}
