import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/shared/widgets/common/method_chip.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Displays structured request and response metadata in the Info tab.
class ResponseInfoView extends StatelessWidget {
  const ResponseInfoView({super.key, required this.response, this.request});

  final ResponseModel response;
  final RequestModel? request;

  @override
  Widget build(BuildContext context) {
    final formattedTimestamp = DateFormat.yMMMd().add_Hms().format(
      response.receivedAt,
    );

    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (request != null) ...[
                  _InfoRow(
                    label: AppStrings.infoMethodLabel,
                    trailing: MethodChip(
                      method: request!.method,
                      compact: true,
                    ),
                  ),
                  const Divider(height: AppSizes.xl),
                  _InfoRow(
                    label: AppStrings.infoUrlLabel,
                    value: request!.url,
                    monospace: true,
                  ),
                  const Divider(height: AppSizes.xl),
                ],
                _InfoRow(
                  label: AppStrings.infoStatusLabel,
                  value:
                      '${response.statusCode} ${response.statusMessage} '
                      '(${response.statusCategory})',
                ),
                const Divider(height: AppSizes.xl),
                _InfoRow(
                  label: AppStrings.infoDurationLabel,
                  value:
                      '${response.formattedDuration} (${response.durationMs} ms)',
                ),
                const Divider(height: AppSizes.xl),
                _InfoRow(
                  label: AppStrings.infoSizeLabel,
                  value: '${response.formattedSize} (${response.sizeBytes} B)',
                ),
                const Divider(height: AppSizes.xl),
                _InfoRow(
                  label: AppStrings.infoContentTypeLabel,
                  value: response.contentType ?? AppStrings.unknownValue,
                  monospace: true,
                ),
                const Divider(height: AppSizes.xl),
                _InfoRow(
                  label: AppStrings.infoReceivedAtLabel,
                  value: formattedTimestamp,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    this.value,
    this.trailing,
    this.monospace = false,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.xs),
        if (trailing != null)
          trailing!
        else
          SelectableText(
            value ?? AppStrings.unknownValue,
            style: monospace
                ? AppTextTheme.monospace(theme.textTheme.bodyMedium)
                : theme.textTheme.bodyMedium,
          ),
      ],
    );
  }
}
