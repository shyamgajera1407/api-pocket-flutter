import 'package:api_pocket/core/constants/app_sizes.dart';
import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/shared/widgets/common/app_button.dart';
import 'package:api_pocket/shared/widgets/common/app_text_field.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// JSON request body editor tab with Format/Clear controls and method gating.
class BodyEditor extends StatelessWidget {
  const BodyEditor({
    super.key,
    required this.isBodyEditable,
    required this.body,
    required this.bodyError,
    required this.onBodyChanged,
    required this.onFormat,
    required this.onClear,
  });

  final bool isBodyEditable;
  final String body;
  final String? bodyError;
  final ValueChanged<String> onBodyChanged;
  final VoidCallback onFormat;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (!isBodyEditable) {
      return ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    EvaIcons.slashOutline,
                    size: AppSizes.iconLg,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    AppStrings.bodyDisabledTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    AppStrings.bodyDisabledHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSizes.sm,
          runSpacing: AppSizes.sm,
          children: [
            Text(
              '${body.length} ${AppStrings.characterCountSuffix}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton.outlined(
                  label: AppStrings.formatJson,
                  icon: EvaIcons.code,
                  onPressed: body.trim().isEmpty ? null : onFormat,
                ),
                const SizedBox(width: AppSizes.sm),
                AppButton.outlined(
                  label: AppStrings.clearBody,
                  icon: EvaIcons.trash2Outline,
                  onPressed: body.isEmpty ? null : onClear,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        AppTextField(
          value: body,
          hint: AppStrings.bodyHint,
          errorText: bodyError,
          monospace: true,
          minLines: AppSizes.bodyEditorMinLines.toInt(),
          maxLines: AppSizes.bodyEditorMaxLines.toInt(),
          keyboardType: TextInputType.multiline,
          onChanged: onBodyChanged,
        ),
      ],
    );
  }
}
