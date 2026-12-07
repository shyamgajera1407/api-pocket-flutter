import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

import 'header_row.dart';
import 'quick_header_chips.dart';

/// Headers tab body containing quick presets, editable rows, and add button.
class HeadersEditor extends StatelessWidget {
  const HeadersEditor({
    super.key,
    required this.headers,
    required this.headerErrors,
    required this.onAddHeader,
    required this.onAddQuickHeader,
    required this.onToggleHeader,
    required this.onUpdateHeader,
    required this.onRemoveHeader,
  });

  final List<HeaderModel> headers;
  final Map<String, String> headerErrors;
  final VoidCallback onAddHeader;
  final void Function(String key, String value) onAddQuickHeader;
  final ValueChanged<String> onToggleHeader;
  final void Function({required String id, String? key, String? value})
  onUpdateHeader;
  final ValueChanged<String> onRemoveHeader;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        QuickHeaderChips(onSelectPreset: onAddQuickHeader),
        const SizedBox(height: AppSizes.lg),
        if (headers.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Text(
                AppStrings.noHeadersHint,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (final header in headers)
            HeaderRow(
              key: ValueKey(header.id),
              header: header,
              keyError: headerErrors[header.id],
              onToggle: () => onToggleHeader(header.id),
              onKeyChanged: (val) => onUpdateHeader(id: header.id, key: val),
              onValueChanged: (val) =>
                  onUpdateHeader(id: header.id, value: val),
              onRemove: () => onRemoveHeader(header.id),
            ),
        const SizedBox(height: AppSizes.sm),
        AppButton.outlined(
          label: AppStrings.addHeader,
          icon: EvaIcons.plus,
          isExpanded: true,
          onPressed: onAddHeader,
        ),
      ],
    );
  }
}
