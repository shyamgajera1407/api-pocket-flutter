import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/theme/text_theme.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/feedback/app_top_message.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../states/response_empty_view.dart';
import '../summary/response_action_bar.dart';

/// Displays HTTP response headers as copyable key/value rows.
class ResponseHeadersView extends StatelessWidget {
  const ResponseHeadersView({super.key, required this.headers});

  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    if (headers.isEmpty) {
      return const ResponseEmptyView(
        title: AppStrings.emptyHeadersTitle,
        subtitle: AppStrings.emptyHeadersSubtitle,
        icon: EvaIcons.code,
      );
    }

    final entries = headers.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResponseActionBar(
          leadingText: '${entries.length} ${AppStrings.responseHeadersTab}',
          copyLabel: AppStrings.copyAllHeaders,
          onCopy: () => _copyAllHeaders(context, entries),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.lg,
              0,
              AppSizes.lg,
              AppSizes.lg,
            ),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _HeaderEntryCard(
                headerKey: entry.key,
                headerValue: entry.value,
                onCopy: () =>
                    _copyValue(context, '${entry.key}: ${entry.value}'),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _copyAllHeaders(
    BuildContext context,
    List<MapEntry<String, String>> entries,
  ) async {
    final text = entries.map((e) => '${e.key}: ${e.value}').join('\n');
    await _copyValue(context, text);
  }

  Future<void> _copyValue(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    AppTopMessage.show(context, message: AppStrings.copiedToClipboard);
  }
}

class _HeaderEntryCard extends StatelessWidget {
  const _HeaderEntryCard({
    required this.headerKey,
    required this.headerValue,
    required this.onCopy,
  });

  final String headerKey;
  final String headerValue;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.md,
          AppSizes.sm,
          AppSizes.xs,
          AppSizes.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    headerKey,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  SelectableText(
                    headerValue,
                    style: AppTextTheme.monospace(theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
            AppButton.icon(
              icon: EvaIcons.copyOutline,
              tooltip: AppStrings.copyHeaderTooltip,
              onPressed: onCopy,
            ),
          ],
        ),
      ),
    );
  }
}
