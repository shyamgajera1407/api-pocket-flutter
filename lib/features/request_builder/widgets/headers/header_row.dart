import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/app_text_field.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Editable row representing a single [HeaderModel] with enable/delete controls.
class HeaderRow extends StatelessWidget {
  const HeaderRow({
    super.key,
    required this.header,
    this.keyError,
    required this.onToggle,
    required this.onKeyChanged,
    required this.onValueChanged,
    required this.onRemove,
  });

  final HeaderModel header;
  final String? keyError;
  final VoidCallback onToggle;
  final ValueChanged<String> onKeyChanged;
  final ValueChanged<String> onValueChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppSizes.compactBreakpoint;

            final checkbox = Semantics(
              label: AppStrings.enableHeaderTooltip,
              checked: header.isEnabled,
              child: Checkbox(
                value: header.isEnabled,
                onChanged: (_) => onToggle(),
              ),
            );

            final keyField = AppTextField(
              value: header.key,
              hint: AppStrings.headerKeyHint,
              errorText: keyError,
              monospace: true,
              enabled: header.isEnabled,
              textInputAction: TextInputAction.next,
              onChanged: onKeyChanged,
            );

            final valueField = AppTextField(
              value: header.value,
              hint: AppStrings.headerValueHint,
              monospace: true,
              enabled: header.isEnabled,
              textInputAction: TextInputAction.done,
              onChanged: onValueChanged,
            );

            final deleteButton = AppButton.icon(
              icon: EvaIcons.trash2Outline,
              tooltip: AppStrings.deleteHeaderTooltip,
              foregroundColor: colorScheme.error,
              onPressed: onRemove,
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  checkbox,
                  Expanded(flex: 2, child: keyField),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(flex: 3, child: valueField),
                  const SizedBox(width: AppSizes.xs),
                  deleteButton,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    checkbox,
                    Expanded(child: keyField),
                    deleteButton,
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                Padding(
                  padding: const EdgeInsets.only(left: AppSizes.md),
                  child: valueField,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
